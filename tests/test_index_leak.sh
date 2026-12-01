#!/usr/bin/env bash
# test_index_leak.sh - `git commit -a` exports GIT_INDEX_FILE (a temp index) to hooks;
# a check-all base_command that builds a temp repo must unset it, or its `git add`
# lands in the OUTER index and the commit dies with "invalid object".
# Real pre-commit (via install.sh) + real check_all.sh; throwaway repos under $TMPDIR.
set -u; unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY  # see header
HARNESS="$(cd "$(dirname "$0")/.." && pwd)"
export AWESOME_HARNESS="$HARNESS"
T="$(mktemp -d "${TMPDIR:-/tmp}/index_leak.XXXXXX")"
trap 'rm -rf "$T"' EXIT
PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); echo "PASS  $1"; }
bad() { FAIL=$((FAIL+1)); echo "FAIL  $1"; [ -n "${2:-}" ] && sed 's/^/      | /' "$2"; }

# temp-repo builders run as the base_command: with and without the unset
BODY='cd "$(mktemp -d "$TMPDIR/inner.XXXXXX")" && git init -q && echo x>f && git add f'
printf '#!/usr/bin/env bash\nunset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY\n%s\n' "$BODY" > "$T/good.sh"
printf '#!/usr/bin/env bash\n%s\n' "$BODY" > "$T/bad.sh"

# run_case NAME SCRIPT -> sets RC (commit -qam exit) and FSCK (fsck exit)
run_case() {
  local R="$T/$1"; mkdir -p "$R"
  ( cd "$R" && git init -q && git config user.email t@t && git config user.name t \
    && git config commit.gpgsign false \
    && printf '{"base_command": "bash %s"}\n' "$2" > .check-all.json \
    && echo a > tracked.txt && git add -A && git commit -q --no-verify -m root ) || return 1
  "$HARNESS/tools/git-hooks/install.sh" "$R" >/dev/null || bad "install into $1"
  echo b >> "$R/tracked.txt"
  ( cd "$R" && TMPDIR="$T" git commit -qam t ) >"$T/$1.log" 2>&1; RC=$?
  ( cd "$R" && git fsck --no-dangling ) >>"$T/$1.log" 2>&1; FSCK=$?
}

run_case good "$T/good.sh"
[ $RC -eq 0 ] && ok "commit -a with unsetting base_command -> exit 0" \
  || bad "commit -a with unsetting base_command (rc=$RC)" "$T/good.log"
[ $FSCK -eq 0 ] && ok "  ...git fsck --no-dangling clean" || bad "  ...fsck (rc=$FSCK)" "$T/good.log"

run_case bad "$T/bad.sh"
[ $RC -ne 0 ] && grep -q "invalid object" "$T/bad.log" && ok "commit -a with leaking base_command (no unset) -> fails" \
  || bad "leaking base_command unexpectedly committed (test cannot detect the leak)" "$T/bad.log"

echo "---"; echo "index-leak: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ]
