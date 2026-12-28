#!/usr/bin/env bash
# Show open unit branches and recent pending dispatches for the current repository.
set -euo pipefail
dispatch="$(dirname "$0")/dispatch-cloud.sh"
if [[ "${1:-}" != --selftest ]]; then
  exec bash "$dispatch" --status-board
fi

board="$(cd "$(dirname "$0")" && pwd)/team-board.sh"
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
git init -q -b main "$fixture"
cd "$fixture"
git config user.name selftest
git config user.email selftest@example.invalid
git commit -qm initial --allow-empty
git remote add origin .
[[ -z "$(bash "$board")" ]]
git branch unit/landed
git switch -qc unit/lead
git commit -qm 'READY: review complete' --allow-empty
git switch -qc unit/lead-worker main
git commit -qm 'BLOCKED: fixture' --allow-empty
git commit -qm 'STATUS: retrying' --allow-empty
git switch -qc unit/done main
git commit -qm DONE --allow-empty
git switch -q main
output="$(bash "$board")"
[[ "$(printf '%s\n' "$output" | wc -l | tr -d ' ')" == 3 ]]
[[ "$output" == *'READY unit/lead '*'m READY: review complete'* ]]
[[ "$output" == *'PUSHED unit/lead-worker '*'m BLOCKED: fixture'* ]]
[[ "$output" == *'DONE unit/done '*'m DONE'* ]]
echo 'team-board selftest passed'
