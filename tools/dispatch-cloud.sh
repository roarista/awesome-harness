#!/usr/bin/env bash
# dispatch-cloud.sh — send a unit spec to a cloud builder (Claude or Codex).
#
# Usage:
#   tools/dispatch-cloud.sh <spec.md> [--codex ENV_ID] [--dry-run] [--force]
#   tools/dispatch-cloud.sh --status
#
# Refuses (exit 2) a spec branch not under unit/, and (exit 4) re-dispatch when
# origin already has the branch with a commit newer than the spec, unless --force.
# --status: one line per dispatch-log entry from the last 48h:
#   PUSHED <branch> <sha> | STALLED <branch> <min> (>30 min) | WAITING <branch> <min>
#
# Requires the spec committed and the branch pushed (cloud clones the PUSHED
# branch), else exit 3. Claude: python3 pty.fork launcher runs ${DISPATCH_CLAUDE_BIN:-claude}
# --cloud "<task>" (needs a TTY; works from background jobs). Codex: codex cloud exec.
set -euo pipefail

SPEC=""
CODEX_ENV=""
DRY=0
FORCE=0
STATUS=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex) CODEX_ENV="${2:-}"; [[ -n "$CODEX_ENV" ]] || { echo "--codex needs ENV_ID" >&2; exit 2; }; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --force) FORCE=1; shift ;;
    --status) STATUS=1; shift ;;
    -*) echo "unknown flag: $1" >&2; exit 2 ;;
    *) SPEC="$1"; shift ;;
  esac
done

spec_branch() { head -n 1 "$1" | sed -n 's/.*(branch: \([^)]*\)).*/\1/p'; }
# age in seconds of an ISO-8601 UTC stamp (python3 stdlib: same on BSD/GNU date)
age_s() { python3 -c 'import sys,time,calendar as c; print(int(time.time())-c.timegm(time.strptime(sys.argv[1],"%Y-%m-%dT%H:%M:%SZ")))' "$1" 2>/dev/null; }

# --- status mode: which dispatched builders pushed / stalled / still running --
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
    if [[ -n "$rsha" ]]; then echo "PUSHED $br $rsha"
    elif [[ "$min" -gt 30 ]]; then echo "STALLED $br $min"
    else echo "WAITING $br $min"; fi
  done < "$LOG"
  exit 0
fi

if [[ -z "$SPEC" || ! -f "$SPEC" ]]; then
  echo "usage: dispatch-cloud.sh <spec.md> [--codex ENV_ID] [--dry-run] [--force] | --status" >&2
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
PROMPT="Read and execute the unit spec at $SPEC exactly (SPEC-SHA: $SHA). Work on branch $BRANCH, create it if missing, push it. Rules: the repo's CLAUDE.md or .claude/CLAUDE.md if present. You are done only after \`git push -u origin $BRANCH\` succeeds; then print the pushed SHA and the VERIFY output. If blocked, commit what you have, push, and put BLOCKED: <reason> in the last commit message."

if [[ -n "$CODEX_ENV" ]]; then
  CMD=(codex cloud exec --env "$CODEX_ENV" "$PROMPT")
else
  PY='import os,pty,re,select,signal,sys,time
pid,fd=pty.fork()
if pid==0: os.execvp(sys.argv[1],sys.argv[1:])
buf=b"";end=time.time()+45
while time.time()<end and not re.search(rb"session_[A-Za-z0-9]+[^A-Za-z0-9]",buf):
  if not select.select([fd],[],[],1)[0]: continue
  try: d=os.read(fd,4096)
  except OSError: break
  if not d: break
  buf+=d
try: os.kill(pid,signal.SIGKILL); os.waitpid(pid,0)  # KILL: cannot be ignored
except OSError: pass
sys.stdout.write(buf.decode("utf-8","replace"))'
  CMD=(python3 -c "$PY" "${DISPATCH_CLAUDE_BIN:-claude}" --cloud "$PROMPT")
fi

if [[ "$DRY" -eq 1 ]]; then
  printf '%q ' "${CMD[@]}"; echo
  exit 0
fi

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
mkdir -p .artifacts

if [[ -n "$CODEX_ENV" ]]; then
  out="$("${CMD[@]}" 2>&1)" || { echo "$out" >&2; exit 1; }
  echo "$out"
  id="$(printf '%s\n' "$out" | grep -oE 'task_[A-Za-z0-9_-]+' | head -n 1 || true)"
  [[ -n "$id" ]] || { echo "no task id in codex output" >&2; exit 1; }
else
  # pty launcher reads up to 45s until a session id (or EOF), kills child, prints output.
  out="$("${CMD[@]}" 2>&1 || true)"
  id="$(printf '%s\n' "$out" | grep -oE 'session_[A-Za-z0-9]+' | head -n 1 || true)"
  [[ -n "$id" ]] || { echo "$out" >&2; echo "no session id captured" >&2; exit 1; }
fi

line="- $ts $id $SPEC"
echo "$line" >> .artifacts/cloud-dispatch.log
echo "$line"
