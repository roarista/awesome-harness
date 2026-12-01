#!/usr/bin/env bash
# test_dispatch_cloud.sh — exercises --dry-run and the unpushed-branch refusal
# of tools/dispatch-cloud.sh in a temp git repo. No real launches.
set -euo pipefail; unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY  # hooks export these (commit -a: temp index); temp-repo git calls would write into the outer repo

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/tools/dispatch-cloud.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
ok()  { echo "PASS: $1"; }
bad() { echo "FAIL: $1"; fail=1; }

git init -q --bare "$TMP/remote.git"
git init -q "$TMP/repo"
cd "$TMP/repo"
git config user.email t@example.com
git config user.name test
mkdir -p .planning/units
SPEC=.planning/units/UX-demo.md
printf '# UX demo (branch: unit/UX-demo)\nVERIFY: true\n' > "$SPEC"
git add "$SPEC"
git commit -qm spec
git remote add origin "$TMP/remote.git"
git push -q -u origin HEAD 2>/dev/null
SHA="$(sha256sum "$SPEC" | awk '{print $1}')"

# 1. dry-run (claude path) prints the launch command with sha + branch
out="$(bash "$SCRIPT" "$SPEC" --dry-run)"
[[ "$out" == script\ -q\ /dev/null\ claude\ --cloud* ]] && ok "dry-run claude command" || bad "dry-run claude command: $out"
[[ "$out" == *"$SHA"* ]] && ok "dry-run includes SPEC-SHA" || bad "dry-run missing sha: $out"
[[ "$out" == *unit/UX-demo* ]] && ok "dry-run includes branch" || bad "dry-run missing branch: $out"
[[ ! -e .artifacts/cloud-dispatch.log ]] && ok "dry-run writes no log" || bad "dry-run wrote log"

# 2. dry-run (codex path)
out="$(bash "$SCRIPT" "$SPEC" --codex env_123 --dry-run)"
[[ "$out" == codex\ cloud\ exec\ --env\ env_123* ]] && ok "dry-run codex command" || bad "dry-run codex command: $out"

# 3. unpushed commit -> exit 3
echo x > other.txt; git add other.txt; git commit -qm local
set +e; err="$(bash "$SCRIPT" "$SPEC" --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 3 ]] && ok "unpushed branch refused (exit 3)" || bad "unpushed: rc=$rc out=$err"
git push -q 2>/dev/null

# 4. uncommitted spec edit -> exit 3
echo more >> "$SPEC"
set +e; err="$(bash "$SCRIPT" "$SPEC" --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 3 ]] && ok "uncommitted spec refused (exit 3)" || bad "uncommitted: rc=$rc out=$err"
git checkout -q -- "$SPEC"

# 5. ignored (untracked) spec -> exit 3
echo 'ignored-*.md' > .gitignore; git add .gitignore; git commit -qm ignore; git push -q 2>/dev/null
IGN=.planning/units/ignored-demo.md
printf '# ign (branch: unit/ign)\n' > "$IGN"
[[ -z "$(git status --porcelain -- "$IGN")" ]] || bad "precondition: ignored spec shows in status"
set +e; err="$(bash "$SCRIPT" "$IGN" --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 3 ]] && ok "ignored spec refused (exit 3)" || bad "ignored: rc=$rc out=$err"

[[ "$fail" -eq 0 ]] && echo "ALL PASS" || { echo "SOME FAILED"; exit 1; }
