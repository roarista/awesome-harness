#!/usr/bin/env bash
# cloud-wait.sh [-C repo] <unit/branch> [base-sha] — wait for a cloud builder, print one line, exit.
# Run it as a BACKGROUND job right after dispatch-cloud.sh: its exit wakes the owning chat.
#   READY|BLOCKED|QUESTION <branch> <sha> <text>   builder's last commit says so
#   QUIET <branch> <sha>    pushed, then nothing for CLOUD_WAIT_QUIET min (default 15): look
#   SILENT <branch> <min>   nothing pushed for CLOUD_WAIT_SILENT min (default 60): ping it
# base-sha: branch head at dispatch (default: current remote head; "none" = branch is new).
set -uo pipefail
if [[ "${1:-}" == -C ]]; then cd "${2:?-C needs a repo dir}" || exit 2; shift 2; fi  # -C <repo>: watch that repo's origin
BR="${1:?usage: cloud-wait.sh [-C repo] <unit/branch> [base-sha]}"
POLL="${CLOUD_WAIT_POLL:-60}"; QUIET=$(( ${CLOUD_WAIT_QUIET:-15} * 60 )); SILENT=$(( ${CLOUD_WAIT_SILENT:-60} * 60 ))
head_sha() { git ls-remote origin "refs/heads/$BR" | cut -f1; }  # fails when offline
if [[ $# -ge 2 ]]; then BASE="$2"; else BASE="$(head_sha)" || { echo "git ls-remote origin failed" >&2; exit 1; }; fi
[[ "$BASE" == none ]] && BASE=""
[[ -n "$BASE" ]] && h0="$(head_sha)" && [[ -z "$h0" ]] && { echo "NOBRANCH $BR: not on $(git remote get-url origin 2>/dev/null) (wrong repo? use -C)" >&2; exit 2; }
start=$SECONDS; last="$BASE"; seen=""; changed=$SECONDS
while :; do
  if sha="$(head_sha)"; then  # offline poll: keep the last known head
    if [[ -n "$sha" && "$sha" != "$last" ]]; then last="$sha"; changed=$SECONDS; fi
    if [[ "$last" != "$BASE" && "$last" != "$seen" ]] && git fetch -q origin "refs/heads/$BR" 2>/dev/null; then
      seen="$last"  # only after a good fetch, so a network drop is retried
      line="$(git log -1 --format=%B "$last" 2>/dev/null | grep -m1 -E '^(QUESTION|BLOCKED|READY):' || true)"
      if [[ -n "$line" ]]; then echo "${line%%:*} $BR $last ${line#*:}"; exit 0; fi
    fi
    if [[ "$last" != "$BASE" ]]; then
      if (( SECONDS - changed >= QUIET )); then echo "QUIET $BR $last"; exit 0; fi
    elif (( SECONDS - start >= SILENT )); then echo "SILENT $BR $(( (SECONDS - start) / 60 ))"; exit 0; fi
  fi
  sleep "$POLL"
done
