#!/usr/bin/env bash
# Hourly sweep. Override with an argument or FLOW_SWEEP, and set FLOW_STATE_DIR for a separate snapshot.
set -eu

selftest() (
  test_dir=$(mktemp -d)
  trap 'rm -rf "$test_dir"' EXIT
  export FLOW_STATE_DIR="$test_dir/state" PATH="$test_dir:$PATH"
  export FLOW_SWEEP="$test_dir/sweep" FIXTURE="$test_dir/output" NOTICES="$test_dir/notices"
  cat > "$FLOW_SWEEP" <<'EOF'
#!/bin/bash
cat "$FIXTURE"
exit "${SWEEP_EXIT:-0}"
EOF
  cat > "$test_dir/osascript" <<'EOF'
#!/bin/bash
cat >/dev/null
printf '%s\n' "$2" >> "$NOTICES"
EOF
  chmod +x "$FLOW_SWEEP" "$test_dir/osascript"
  printf 'WAITING unit/lead\n' > "$FIXTURE"
  [[ -z "$(bash "$0" 2>&1)" && ! -e "$NOTICES" && ! -e "$FLOW_STATE_DIR/alerts.log" ]]
  [[ -z "$(bash "$0" 2>&1)" && ! -e "$NOTICES" && ! -e "$FLOW_STATE_DIR/alerts.log" ]]
  printf 'BLOCKED: injected\n' >> "$FIXTURE"
  [[ -z "$(bash "$0" "$FLOW_SWEEP" 2>&1)" ]]
  grep -qx 'BLOCKED: injected' "$NOTICES"
  grep -q 'BLOCKED: injected$' "$FLOW_STATE_DIR/alerts.log"
  [[ -z "$(bash "$0" 2>&1)" && "$(wc -l < "$NOTICES")" -eq 1 ]]
  printf 'READY unit/lead\n' > "$FIXTURE"
  [[ -z "$(SWEEP_EXIT=7 bash "$0" 2>&1)" ]]
  grep -qx 'Sweep failed (exit 7)' "$NOTICES"
  grep -q 'Sweep failed (exit 7)$' "$FLOW_STATE_DIR/alerts.log"
  grep -qx 'BLOCKED: injected' "$FLOW_STATE_DIR/last"
  [[ -z "$(bash "$0" 2>&1)" ]]
  grep -qx 'READY unit/lead' "$NOTICES"
  echo 'flow-check-cron selftest passed (silent repeat, new BLOCKED, failure, recovery)'
)
if [[ "${1:-}" == --selftest ]]; then
  selftest
  exit
fi

# launchd runs this without a terminal. Leave actionable results in alerts.log.
exec >/dev/null 2>&1
umask 077
sweep=${1:-${FLOW_SWEEP:-$HOME/.claude/tools/flow/sweep.sh}}
state=${FLOW_STATE_DIR:-$HOME/.claude/logs/flow-check}
mkdir -p "$state" || exit 0
next=$(mktemp "$state/sweep.XXXXXX") || exit 0
trap 'rm -f "$next"' EXIT
export LC_ALL=C
last="$state/last"
if "$sweep" > "$next"; then
  [[ -f "$last" ]] || last=/dev/null
  alerts=$(comm -13 <(sort -u "$last") <(sort -u "$next") |
    awk '/^(QUESTION|BLOCKED|READY)([[:space:]:]|$)/') || exit 0
  mv -f "$next" "$state/last" || exit 0
else
  alerts="Sweep failed (exit $?)"
fi
[[ -n "$alerts" ]] || exit 0
printf '%s\n' "$alerts" | while IFS= read -r line; do
  printf '%s %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$line"
done >> "$state/alerts.log"
if command -v osascript >/dev/null; then
  osascript - "$alerts" <<'APPLESCRIPT' || true
on run argv
    display notification (item 1 of argv) with title "Flow check"
end run
APPLESCRIPT
fi
