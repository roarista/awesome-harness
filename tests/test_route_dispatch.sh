#!/usr/bin/env bash
# route-dispatch: build LAUNCH answers end with a DISPATCH line (cloud when the
# caller repo has a GitHub origin, local otherwise); judgment tasks print none.
# Legacy path only (FMR_DISABLE=1). Run: bash tests/test_route_dispatch.sh
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
ROUTER="$REPO/tools/route-model.sh"
fail=0
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/gh" "$tmp/none"
git -C "$tmp/gh" init -q && git -C "$tmp/gh" remote add origin https://github.com/example/repo.git
git -C "$tmp/none" init -q

route() { (cd "$1" && FMR_DISABLE=1 FMR_CWD="$1" bash "$ROUTER" "$2"); }
check() {  # name, output, expected-grep-or-"!DISPATCH"
  if [[ "$3" == "!DISPATCH" ]]; then
    grep -q '^DISPATCH:' <<<"$2" && { echo "FAIL $1"; printf '%s\n' "$2"; fail=1; return; }
  else
    [[ "$(tail -n1 <<<"$2")" == $3* ]] || { echo "FAIL $1"; printf '%s\n' "$2"; fail=1; return; }
  fi
  echo "PASS $1"
}

check "github origin + build -> cloud" "$(route "$tmp/gh" "implement the login endpoint")" \
  "DISPATCH: cloud -> ~/.claude/tools/dispatch-cloud.sh <spec>"
check "no origin + build -> local" "$(route "$tmp/none" "implement the login endpoint")" \
  "DISPATCH: local (no GitHub origin)"
check "audit task -> no DISPATCH" "$(route "$tmp/gh" "audit the router diff")" "!DISPATCH"
check "do-not-launch -> no DISPATCH" "$(route "$tmp/gh" "fix a typo in README")" "!DISPATCH"

[[ "$fail" -eq 0 ]] && echo "OK: all route-dispatch tests passed" || { echo "FAILED"; exit 1; }
