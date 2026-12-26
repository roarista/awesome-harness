#!/usr/bin/env bash
# test_dispatch_hang.sh — a child that never finishes dying must not hang dispatch-cloud.sh.
# Simulated: sitecustomize makes every waitpid report "still running" (a blocking one sleeps).
set -euo pipefail; unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY
S="$(cd "$(dirname "$0")/.." && pwd)/tools/dispatch-cloud.sh"; TMP="$(mktemp -d)"; trap 'rm -r "$TMP"' EXIT
git init -q --bare "$TMP/r.git"; git init -q "$TMP/a"; cd "$TMP/a"
git config user.email t@example.com; git config user.name t
printf '# X (branch: unit/X)\n' > s.md; git add s.md; git commit -qm s; git remote add origin "$TMP/r.git"; git push -q -u origin HEAD
mkdir "$TMP/py"; printf 'import os, time\nos.waitpid = lambda pid, opt: (0, 0) if opt else time.sleep(30) or (pid, 0)\n' > "$TMP/py/sitecustomize.py"
printf '#!/bin/sh\necho "session_HANG1 ok"; sleep 60\n' > "$TMP/fake"; chmod +x "$TMP/fake"
t0=$SECONDS; out="$(PYTHONPATH="$TMP/py" DISPATCH_CLAUDE_BIN="$TMP/fake" bash "$S" s.md --claude 2>/dev/null)"; took=$((SECONDS - t0))
if [[ "$out" == *"session_HANG1 s.md" && "$took" -lt 12 ]]; then echo "PASS: unreaped child, done in ${took}s"
else echo "FAIL: ${took}s out=$out"; exit 1; fi
