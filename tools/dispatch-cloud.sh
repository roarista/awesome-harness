#!/usr/bin/env bash
# dispatch-cloud.sh — send a unit spec to a cloud builder (Claude or Codex).
#
# Usage:
#   tools/dispatch-cloud.sh <spec.md> [--codex|--claude] [--dry-run] [--force]
#   Default is Codex Cloud, gpt-6.2-sol, low effort (Ro 12-26, Claude quota is short); Claude needs --claude.
#   Audits: DISPATCH_CODEX_MODEL=gpt-6.3-astra, so builder and auditor differ.
#   tools/dispatch-cloud.sh --status
#
# Refuses (exit 2) a spec branch not under unit/, and (exit 4) re-dispatch when
# origin already has the branch with a commit newer than the spec, unless --force.
# --status: one line per branch, using its latest dispatch from the last 48h:
#   QUESTION <branch> <sha> <question> | BLOCKED <branch> <sha> <reason>
#   PUSHED <branch> <sha> | STALLED <branch> <min> (>30 min) | WAITING <branch> <min>
#   SILENT <branch> <min>: pushed, not READY, no push for >20 min (re-dispatch --force)
# A branch already merged into origin/main is not listed.
# Reads the dispatch logs of every worktree of this repo.
#
# Requires the spec committed and the branch pushed (cloud clones the PUSHED
# branch), else exit 3. The Python PTY launcher runs Claude or Codex with
# --cloud "<task>" and works from background jobs. Override binaries with
# DISPATCH_CLAUDE_BIN or DISPATCH_CODEX_BIN. Codex detaches after
# DISPATCH_CODEX_WAIT seconds (positive number, default 25) and logs one line.
set -euo pipefail

SPEC=""
CODEX=1
CLAUDE=0
PICKED=0
DRY=0
FORCE=0
STATUS=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex)
      if [[ -n "${2:-}" && "$2" != -* ]]; then
        echo "--codex takes no argument; put the spec path before --codex" >&2
        exit 2
      fi
      CODEX=1; PICKED=1; shift ;;
    --claude) CLAUDE=1; PICKED=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --force) FORCE=1; shift ;;
    --status) STATUS=1; shift ;;
    --status-board) STATUS=2; shift ;;
    -*) echo "unknown flag: $1" >&2; exit 2 ;;
    *) SPEC="$1"; shift ;;
  esac
done

# Codex by default (Ro 12-26): Claude only with --claude.
# Router (Ro 12-28): no flag given and Codex headroom <10% per `fmr status` -> Claude. Unreadable -> Codex.
if [[ "$PICKED" -eq 0 && "$STATUS" -eq 0 ]]; then
  hr="$(cd "${FMR_HOME:-$HOME/Downloads/free-model-router}" 2>/dev/null && .venv/bin/python -m fmr status 2>/dev/null | awk '$1=="codex/codex"{gsub("%","",$4);print $4;exit}')"
  if [[ "$hr" =~ ^[0-9]+$ && "$hr" -lt 10 ]]; then echo "router: Codex headroom ${hr}% -> Claude" >&2; CLAUDE=1; fi
fi
if [[ "$CLAUDE" -eq 1 ]]; then CODEX=0; fi

if [[ "$CODEX" -eq 1 ]]; then
  wait_value="${DISPATCH_CODEX_WAIT:-25}"
  if ! [[ "$wait_value" =~ ^[0-9]+([.][0-9]+)?$ && "$wait_value" =~ [1-9] ]]; then
    echo "DISPATCH_CODEX_WAIT must be a positive number" >&2
    exit 2
  fi
fi

spec_branch() { head -n 1 "$1" | sed -n 's/.*(branch: \([^),;[:space:]]*\).*/\1/p'; }  # first token only
# age in seconds of an ISO-8601 UTC stamp (python3 stdlib: same on BSD/GNU date)
age_s() { python3 -c 'import sys,time,calendar as c; print(int(time.time())-c.timegm(time.strptime(sys.argv[1],"%Y-%m-%dT%H:%M:%SZ")))' "$1" 2>/dev/null; }

# --- status mode: dispatched builder outcomes and pending work -------------
if [[ "$STATUS" -ne 0 ]]; then
  exec bash "$(dirname "$0")/dispatch-status.sh" "$STATUS"
fi

if [[ -z "$SPEC" || ! -f "$SPEC" ]]; then
  echo "usage: dispatch-cloud.sh <spec.md> [--codex] [--dry-run] [--force] | --status" >&2
  exit 2
fi

# --- clean-enough state: spec committed, branch pushed ---------------------
# status --porcelain is silent for ignored files, so also require it in HEAD.
if ! git cat-file -e "HEAD:./$SPEC" 2>/dev/null; then
  echo "REFUSE: spec $SPEC is not tracked in HEAD; commit it first" >&2
  exit 3
fi
if [[ -n "$(git status --porcelain -- "$SPEC")" ]]; then
  echo "REFUSE: spec $SPEC has uncommitted changes; commit it first" >&2
  exit 3
fi
if ! unpushed="$(git rev-list '@{u}..HEAD' 2>/dev/null)"; then
  echo "REFUSE: current branch has no upstream; push it first" >&2
  exit 3
fi
if [[ -n "$unpushed" ]]; then
  echo "REFUSE: branch has unpushed commits; push it first (cloud clones the pushed branch)" >&2
  exit 3
fi

# --- build prompt -----------------------------------------------------------
SHA="$( (command -v sha256sum >/dev/null && sha256sum "$SPEC" || shasum -a 256 "$SPEC") | awk '{print $1}')"
BRANCH="$(spec_branch "$SPEC")"
if [[ -z "$BRANCH" ]]; then
  echo "spec header has no '(branch: X)': $SPEC" >&2
  exit 2
fi
if [[ "$BRANCH" != unit/* ]]; then
  echo "REFUSE: branch '$BRANCH' does not start with unit/" >&2
  exit 2
fi

# --- dedupe: origin already has newer work on this branch -------------------
rsha="$(git ls-remote origin "refs/heads/$BRANCH" | awk '{print $1}' | head -n 1)"
if [[ -n "$rsha" && "$FORCE" -eq 0 ]]; then
  spec_t="$(git log -1 --format=%ct -- "$SPEC")"
  git cat-file -e "$rsha^{commit}" 2>/dev/null || git fetch -q origin "refs/heads/$BRANCH" 2>/dev/null || true
  remote_t="$(git log -1 --format=%ct "$rsha" 2>/dev/null || echo 9999999999)"
  if [[ "$remote_t" -gt "$spec_t" ]]; then
    echo "REFUSE: origin/$BRANCH ($rsha) is newer than the spec; already dispatched? use --force" >&2
    exit 4
  fi
fi
PROMPT="Read and execute the unit spec at $SPEC exactly (SPEC-SHA: $SHA). Work on branch $BRANCH, create it if missing, push it. Rules: the repo's CLAUDE.md or .claude/CLAUDE.md if present. LEADS orient before splitting work: graphify query|explain|path|affected if graphify-out/graph.json exists, semgrep for every place a pattern occurs, rg for text; pass each sub-agent only the files it owns. Coding loop (awesomeharness, every agent that writes code): before writing, grep for existing code to reuse and stop if it is already covered; least code (stdlib > installed dep > new code), no unrequested abstractions or deps; no source file over 200 lines (shrink touched ones); TypeScript: run \`trellis audit . --json --baseline .artifacts/trellis/baseline.json\` if present (exit 2 = fix before READY); run the repo's lint/typecheck and any check-all/quality-gate script; run touched tests, then the full suite once before READY and paste real output; never force/reset/clean/stash away unrelated work; scoped commits; nobody approves their own work. Save tokens: read with rg and line ranges, not whole files or full logs; sub-agents get short specs, not your transcript. You are done only after \`git push -u origin $BRANCH\` succeeds; then print the pushed SHA and the VERIFY output. When finished, make the last commit message contain a line starting READY: <one line>. Before every push, git fetch origin $BRANCH: if the sha256 of $SPEC as fetched from origin/$BRANCH differs from SPEC-SHA (the spec file itself never contains a SPEC-SHA line; do not look for one), a newer builder owns the branch, so do not push to it; push your work to $BRANCH-old-${SHA:0:8} instead and stop. Cloud limits: sign-in challenges, browser downloads and tight timing checks can fail only because of the cloud. Run each such failing test ONCE on plain main in this session (never rerun it there); only if it passes on main, rerun it up to 2 more times on your branch. Fails on main too: not a block, finish and name it after READY as UNTESTED. Fails only on your branch: real, fix it. Missing repo tools or gates in the cloud env (Trellis baseline, Gitleaks, Semgrep, pinned pnpm, typst, harness prerequisites) are never a block: run what exists, list the rest after READY as UNTESTED; the landing check runs the full gate. If blocked, commit what you have, push, and put BLOCKED: <reason> in the last commit message. Push a commit starting STATUS: <step done, what runs next> after each CHANGE step and at least every 15 min, including during long checks, so silence means stuck. A STATUS push is not the end: keep working in the same turn until the last commit says READY, BLOCKED or QUESTION. Never ask a human or wait for one: no questions, no approval requests, never end a turn waiting for input. For an open question pick the most reversible option, write ASSUMPTION: <choice> in the commit message, and keep going. Only if you cannot continue at all (needs a secret, paid spend, production access, or the spec contradicts itself): commit, push, and make the last commit message start with QUESTION: <one question> DEFAULT: <what you would do>. The orchestrator answers in the spec and re-dispatches."

# Codex Cloud: no root, no sudo, env install script never runs (12-15); Codex builds only, gates run in the Claude env. Prompts check needs history.
[[ "$CODEX" -eq 1 ]] && PROMPT="Step 0, before anything else: run \`git fetch --unshallow || true\`. $PROMPT"

PY='import os,pty,re,select,signal,sys,time
codex=sys.argv[1]=="1"
wait=float(os.environ.get("DISPATCH_CODEX_WAIT") or "25") if codex else 45
signal.signal(signal.SIGCHLD,signal.SIG_DFL); pid,fd=pty.fork()  # inherited SIG_IGN would make waitpid raise
if pid==0:
  try: os.execvp(sys.argv[2],sys.argv[2:])
  except OSError as exc:
    print(f"Error: {exc}",file=sys.stderr,flush=True)
    os._exit(1)
buf=b""; eof=False
end=time.monotonic()+wait
while codex or not re.search(rb"session_[A-Za-z0-9]+[^A-Za-z0-9]",buf):
  remaining=end-time.monotonic()
  if remaining<=0: break
  if not select.select([fd],[],[],min(1,remaining))[0]: continue
  try: d=os.read(fd,4096)
  except OSError: d=b""
  if not d:
    eof=True
    break
  buf+=d
try: os.kill(pid,signal.SIGKILL)  # KILL: cannot be ignored
except OSError: pass
os.close(fd)  # a dying child can hang forever on an open pty, so never wait without a limit
for _ in range(50):
  if os.waitpid(pid,os.WNOHANG)[0] or time.sleep(.1): break
output=buf.decode("utf-8","replace")
if codex:
  # Strip terminal styling before matching the cloud title, spinner or error.
  # Real codex shows ☁️/spinner only in OSC titles: match markers with OSC kept, errors without.
  csi=re.sub(r"\x1b\[[0-?]*[ -/]*[@-~]","",output)
  plain=re.sub(r"\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)","",csi)
  error="Error:" in plain
  missing=not eof and not re.search(r"☁️|[⠀-⣿]",csi)
  if error or missing:
    if plain: print("\n".join(plain.splitlines()[-40:]),file=sys.stderr)
    if not error:
      print("No Codex Cloud launch confirmation captured",file=sys.stderr)
    sys.exit(1)
else:
  sys.stdout.write(output)'
BIN="${DISPATCH_CLAUDE_BIN:-claude}"; EFFORT=(--effort "${DISPATCH_EFFORT-high}"); [[ -n "${DISPATCH_EFFORT-high}" ]] || EFFORT=()  # DISPATCH_EFFORT= : CLI default
# Ro 12-26: Codex = Sol 6.2 (override DISPATCH_CODEX_MODEL). Effort: --cloud refuses -c overrides, so low comes from ~/.codex/config.toml.
if [[ "$CODEX" -eq 1 ]]; then BIN="${DISPATCH_CODEX_BIN:-codex}"; EFFORT=(-m "${DISPATCH_CODEX_MODEL:-gpt-6.2-sol}"); fi
# CODEX_CLOUD_ENV=<env id>: pin the saved Codex Cloud environment (else Codex picks one from the repo remote).
[[ "$CODEX" -eq 1 && -n "${CODEX_CLOUD_ENV:-}" ]] && EFFORT+=(--env "$CODEX_CLOUD_ENV")
CMD=(python3 -c "$PY" "$CODEX" "$BIN" ${EFFORT[@]+"${EFFORT[@]}"} --cloud "$PROMPT")

if [[ "$DRY" -eq 1 ]]; then
  printf '%q ' "${CMD[@]}"; echo
  exit 0
fi

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
mkdir -p .artifacts

if [[ "$CODEX" -eq 1 ]]; then
  "${CMD[@]}" || exit 1
  id=codex-cloud
else
  # pty launcher reads up to 45s until a session id (or EOF), kills child, prints output.
  out="$("${CMD[@]}" 2>&1 || true)"
  id="$(printf '%s\n' "$out" | grep -oE 'session_[A-Za-z0-9]+' | head -n 1 || true)"
  [[ -n "$id" ]] || { echo "$out" >&2; echo "no session id captured" >&2; exit 1; }
fi

line="- $ts $id $SPEC"
echo "$line" >> .artifacts/cloud-dispatch.log
echo "$line"
echo "NEXT: run in the background, its exit wakes you: $(dirname "$0")/cloud-wait.sh $BRANCH ${rsha:-none}" >&2
