#!/usr/bin/env bash
# dispatch-cloud.sh — send a unit spec to a cloud builder (Claude or Codex).
#
# Usage:
#   tools/dispatch-cloud.sh <spec.md> [--codex] [--dry-run] [--force]
#   tools/dispatch-cloud.sh --status
#
# Refuses (exit 2) a spec branch not under unit/, and (exit 4) re-dispatch when
# origin already has the branch with a commit newer than the spec, unless --force.
# --status: one line per branch, using its latest dispatch from the last 48h:
#   QUESTION <branch> <sha> <question> | BLOCKED <branch> <sha> <reason>
#   PUSHED <branch> <sha> | STALLED <branch> <min> (>30 min) | WAITING <branch> <min>
#
# Requires the spec committed and the branch pushed (cloud clones the PUSHED
# branch), else exit 3. The Python PTY launcher runs Claude or Codex with
# --cloud "<task>" and works from background jobs. Override binaries with
# DISPATCH_CLAUDE_BIN or DISPATCH_CODEX_BIN. Codex detaches after
# DISPATCH_CODEX_WAIT seconds (positive number, default 25) and logs one line.
set -euo pipefail

SPEC=""
CODEX=0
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
      CODEX=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --force) FORCE=1; shift ;;
    --status) STATUS=1; shift ;;
    -*) echo "unknown flag: $1" >&2; exit 2 ;;
    *) SPEC="$1"; shift ;;
  esac
done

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
if [[ "$STATUS" -eq 1 ]]; then
  LOG=.artifacts/cloud-dispatch.log
  [[ -f "$LOG" ]] || exit 0
  remote="$(git ls-remote origin 'refs/heads/*')" || { echo "git ls-remote origin failed" >&2; exit 1; }
  while read -r _ ts _id spec _rest; do
    age="$(age_s "$ts")" || continue
    [[ -n "$age" && "$age" -le 172800 && -f "$spec" ]] || continue
    br="$(spec_branch "$spec")"; [[ -n "$br" ]] || continue
    min=$((age / 60))
    rsha="$(printf '%s\n' "$remote" | awk -v r="refs/heads/$br" '$2==r {print $1}')"
    if [[ -n "$rsha" ]]; then
      state="PUSHED $br $rsha"
      if git cat-file -e "$rsha" 2>/dev/null || git fetch -q origin "refs/heads/$br" 2>/dev/null; then
        message="$(git log -1 --format=%B "$rsha" 2>/dev/null || true)"
        state="$(printf '%s\n' "$message" | awk -v br="$br" -v sha="$rsha" '
          /^QUESTION:/ { sub(/^QUESTION:[[:blank:]]*/, ""); print "QUESTION", br, sha, $0; found=1; exit }
          /^BLOCKED:/ && !blocked { sub(/^BLOCKED:[[:blank:]]*/, ""); reason=$0; blocked=1 }
          END {
            if (!found && blocked) print "BLOCKED", br, sha, reason
            if (!found && !blocked) print "PUSHED", br, sha
          }')"
      fi
      printf '%s\n' "$state"
    elif [[ "$min" -gt 30 ]]; then echo "STALLED $br $min"
    else echo "WAITING $br $min"; fi
  done < "$LOG" | awk '{ line[NR]=$0; branch[NR]=$2; latest[$2]=NR }
    END { for (i=1; i<=NR; i++) if (latest[branch[i]]==i) print line[i] }'
  exit 0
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
PROMPT="Read and execute the unit spec at $SPEC exactly (SPEC-SHA: $SHA). Work on branch $BRANCH, create it if missing, push it. Rules: the repo's CLAUDE.md or .claude/CLAUDE.md if present. You are done only after \`git push -u origin $BRANCH\` succeeds; then print the pushed SHA and the VERIFY output. When finished, make the last commit message contain a line starting READY: <one line>. Before every push, git fetch origin $BRANCH: if $SPEC there no longer has SPEC-SHA, a newer builder owns the branch, so do not push to it; push your work to $BRANCH-old-${SHA:0:8} instead and stop. Cloud limits: sign-in challenges, browser downloads and tight timing checks can fail only because of the cloud. Run each such failing test 3 times on your branch and 3 times on plain main in this session. Fails on main too: not a block, finish and name it after READY as UNTESTED. Fails only on your branch: real, fix it. If blocked, commit what you have, push, and put BLOCKED: <reason> in the last commit message. Never ask a human or wait for one: no questions, no approval requests, never end a turn waiting for input. For an open question pick the most reversible option, write ASSUMPTION: <choice> in the commit message, and keep going. Only if you cannot continue at all (needs a secret, paid spend, production access, or the spec contradicts itself): commit, push, and make the last commit message start with QUESTION: <one question> DEFAULT: <what you would do>. The orchestrator answers in the spec and re-dispatches."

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
BIN="${DISPATCH_CLAUDE_BIN:-claude}"
if [[ "$CODEX" -eq 1 ]]; then BIN="${DISPATCH_CODEX_BIN:-codex}"; fi
CMD=(python3 -c "$PY" "$CODEX" "$BIN" --cloud "$PROMPT")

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
