#!/usr/bin/env bash
# test_cloud_wait.sh — cloud-wait.sh against a local bare remote. No real builders.
set -euo pipefail; unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY
W="$(cd "$(dirname "$0")/.." && pwd)/tools/cloud-wait.sh"; TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT; fail=0
check() { if [[ "$2" == $3 ]]; then echo "PASS: $1"; else echo "FAIL: $1: got '$2'"; fail=1; fi; }
git init -q --bare "$TMP/r.git"; git init -q "$TMP/a"; cd "$TMP/a"
git config user.email t@example.com; git config user.name t
git commit -q --allow-empty -m spec; git remote add origin "$TMP/r.git"; git push -q origin HEAD:refs/heads/unit/X
git clone -q "$TMP/r.git" "$TMP/b" 2>/dev/null; git -C "$TMP/b" config user.email b@example.com; git -C "$TMP/b" config user.name b; git -C "$TMP/b" checkout -q -B x origin/unit/X
push() { git -C "$TMP/b" commit -q --allow-empty -m "$1"; git -C "$TMP/b" push -q origin "HEAD:refs/heads/${2:-unit/X}"; }
export CLOUD_WAIT_POLL=1 CLOUD_WAIT_QUIET=1 CLOUD_WAIT_SILENT=1
for k in READY BLOCKED QUESTION; do
  bash "$W" unit/X > "$TMP/o" & p=$!; sleep 2; push "work in progress"; sleep 2; push "$k: some text"; wait $p
  check "$k wakes after an interim push" "$(cat "$TMP/o")" "$k unit/X * some text"
done
check "marker in the body counts" "$(b=$(git ls-remote origin refs/heads/unit/X | cut -f1); push "$(printf 'title\n\nREADY: body')"; bash "$W" unit/X "$b")" "READY unit/X * body"
check "new branch with base none" "$(push "READY: new" unit/N; bash "$W" unit/N none)" "READY unit/N * new"
check "old marker does not wake it" "$(CLOUD_WAIT_SILENT=0 bash "$W" unit/N)" "SILENT unit/N 0"
check "push without marker goes quiet" "$(b=$(git ls-remote origin refs/heads/unit/X | cut -f1); push plain; CLOUD_WAIT_QUIET=0 bash "$W" unit/X "$b")" "QUIET unit/X *"
mkdir "$TMP/bin"; printf '#!/bin/bash\nif [[ "$1" == fetch && ! -e "%s" ]]; then touch "%s"; exit 1; fi\nexec "%s" "$@"\n' "$TMP/failed" "$TMP/failed" "$(command -v git)" > "$TMP/bin/git"; chmod +x "$TMP/bin/git"
check "failed fetch is retried" "$(b=$(git ls-remote origin refs/heads/unit/X | cut -f1); push "READY: later"; PATH="$TMP/bin:$PATH" bash "$W" unit/X "$b")" "READY unit/X * later"
check "branch missing on origin is loud" "$(bash "$W" unit/NOPE abc123 2>&1; echo $?)" "NOBRANCH unit/NOPE*2"
check "-C watches another repo" "$(cd /; bash "$W" -C "$TMP/a" unit/N none)" "READY unit/N * new"
git remote set-url origin "$TMP/missing.git"; check "offline start is an error" "$(bash "$W" unit/X 2>/dev/null; echo $?)" "1"
exit $fail
