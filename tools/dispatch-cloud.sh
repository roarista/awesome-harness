#!/usr/bin/env bash
# dispatch-cloud.sh — send a unit spec to a cloud builder (Claude or Codex).
#
# Usage:
#   tools/dispatch-cloud.sh <spec.md> [--codex ENV_ID] [--dry-run]
#
# Requires the spec committed and the branch pushed (cloud clones the PUSHED
# branch), else exit 3. Claude launch: script -q /dev/null claude --cloud "<task>"
# (claude --cloud refuses non-TTY). Codex launch: codex cloud exec --env ID "<task>".
set -euo pipefail

SPEC=""
CODEX_ENV=""
DRY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex) CODEX_ENV="${2:-}"; [[ -n "$CODEX_ENV" ]] || { echo "--codex needs ENV_ID" >&2; exit 2; }; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -*) echo "unknown flag: $1" >&2; exit 2 ;;
    *) SPEC="$1"; shift ;;
  esac
done

if [[ -z "$SPEC" || ! -f "$SPEC" ]]; then
  echo "usage: dispatch-cloud.sh <spec.md> [--codex ENV_ID] [--dry-run]" >&2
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
if command -v sha256sum >/dev/null 2>&1; then
  SHA="$(sha256sum "$SPEC" | awk '{print $1}')"
else
  SHA="$(shasum -a 256 "$SPEC" | awk '{print $1}')"
fi
BRANCH="$(head -n 1 "$SPEC" | sed -n 's/.*(branch: \([^)]*\)).*/\1/p')"
if [[ -z "$BRANCH" ]]; then
  echo "spec header has no '(branch: X)': $SPEC" >&2
  exit 2
fi
PROMPT="Read and execute the unit spec at $SPEC exactly (SPEC-SHA: $SHA). Work on branch $BRANCH, create it if missing, push it. Rules: ~/.claude/CLAUDE.md. Finish by printing the VERIFY output."

if [[ -n "$CODEX_ENV" ]]; then
  CMD=(codex cloud exec --env "$CODEX_ENV" "$PROMPT")
else
  CMD=(script -q /dev/null claude --cloud "$PROMPT")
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
  # Launch under script (fake TTY); kill after 30s, then grep the session id.
  # perl alarm instead of `timeout` (absent on stock macOS).
  out="$(perl -e '$t=shift; $p=fork; if(!$p){exec @ARGV} $SIG{ALRM}=sub{kill "TERM",$p; exit 0}; alarm $t; waitpid $p,0' 30 "${CMD[@]}" 2>&1 || true)"
  id="$(printf '%s\n' "$out" | grep -oE 'session_[A-Za-z0-9]+' | head -n 1 || true)"
  [[ -n "$id" ]] || { echo "$out" >&2; echo "no session id captured" >&2; exit 1; }
fi

line="- $ts $id $SPEC"
echo "$line" >> .artifacts/cloud-dispatch.log
echo "$line"
