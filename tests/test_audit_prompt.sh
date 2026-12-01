#!/usr/bin/env bash
# test_audit_prompt.sh — planted cases for tools/audit-prompt.sh in a temp git repo.
set -uo pipefail; unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY  # hooks export these (commit -a: temp index); temp-repo git calls would write into the outer repo

TOOL="$(cd "$(dirname "$0")/.." && pwd)/tools/audit-prompt.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fails=0
fence='```'

ok()   { echo "ok   $1"; }
bad()  { echo "FAIL $1"; cat "$TMP/out.txt"; fails=$((fails + 1)); }
oop()  { sed -n '/^OUT-OF-PLAN FILES:/,/^$/p' "$TMP/out.txt"; }

cd "$TMP" || exit 1
git init -q -b main repo && cd repo || exit 1
git config user.email t@example.com && git config user.name t
cat >spec.md <<EOF
# T1 demo (branch: unit/T1-demo)
CHANGE: (1) edit src/a.sh to print hi; (2) add tests/t.sh. Keep it small
GOAL: a prints hi
VERIFY:
${fence}bash
bash src/a.sh
${fence}
EOF
mkdir -p src tests && echo 'echo old' >src/a.sh
git add -A && git commit -qm base
base="$(git rev-parse HEAD)"

# (a) clean in-plan change -> no out-of-plan files
echo 'echo hi' >src/a.sh && echo 'true' >tests/t.sh
mkdir -p .artifacts && echo x >.artifacts/note && echo n >.now.md
git add -A && git commit -qm inplan
bash "$TOOL" spec.md "$base" >"$TMP/out.txt" 2>&1
if oop | grep -q '(none)' && ! oop | grep -qE 'src/a.sh|tests/t.sh|\.artifacts|\.now'; then
  ok "a: clean in-plan change has no out-of-plan files"; else bad "a: clean in-plan"; fi
grep -q '^1\. \[CHANGE\] (1) edit src/a.sh to print hi' "$TMP/out.txt" \
  && grep -q '\[CHANGE\] (2) add tests/t.sh' "$TMP/out.txt" \
  && grep -q '\[CHANGE\] Keep it small' "$TMP/out.txt" \
  && grep -q '\[GOAL\] a prints hi' "$TMP/out.txt" \
  && grep -q '\[VERIFY\] bash src/a.sh' "$TMP/out.txt" \
  && ok "a: checklist split on '. ' and ';'" || bad "a: checklist"
grep -q '^SPEC_SHA256: [0-9a-f]\{64\}$' "$TMP/out.txt" && grep -q 'FULL DIFF' "$TMP/out.txt" \
  && ok "a: sha256 and diff present" || bad "a: sha/diff"

# (b) extra unplanned file -> listed under OUT-OF-PLAN
echo 'rm -rf /' >sneaky.sh && git add -A && git commit -qm sneaky
bash "$TOOL" spec.md "$base" >"$TMP/out.txt" 2>&1
if oop | grep -q '^  sneaky.sh$' && ! oop | grep -q 'src/a.sh'; then
  ok "b: unplanned file listed under OUT-OF-PLAN"; else bad "b: unplanned file"; fi

# (c) no receipt -> RECEIPT: MISSING; with receipt -> contents shown
grep -q '^RECEIPT: MISSING$' "$TMP/out.txt" && ok "c: no receipt -> RECEIPT: MISSING" || bad "c: missing receipt"
mkdir -p .artifacts/receipts && echo '{"status": "PASS"}' >.artifacts/receipts/spec.json
bash "$TOOL" spec.md "$base" >"$TMP/out.txt" 2>&1
grep -q '"status": "PASS"' "$TMP/out.txt" && ! grep -q 'RECEIPT: MISSING' "$TMP/out.txt" \
  && ok "c: present receipt is printed" || bad "c: receipt contents"

[[ "$fails" -eq 0 ]] && echo "ALL PASS" || { echo "$fails FAILED"; exit 1; }
