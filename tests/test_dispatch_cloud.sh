#!/usr/bin/env bash
# test_dispatch_cloud.sh — exercises --dry-run, refusals and the no-TTY pty
# launch (fake Claude and Codex binaries) in a temp git repo. No real launches.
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

unset CODEX_CLOUD_ENV DISPATCH_CODEX_MODEL DISPATCH_EFFORT
out="$(CODEX_CLOUD_ENV=env_123 bash "$SCRIPT" "$SPEC" --dry-run)"
[[ "$out" == *codex\ -m\ gpt-6.2-sol\ --env\ env_123\ --cloud* ]] && ok "pinned env keeps the model" || bad "pinned env drops the model"
# 1. dry-run (claude path) prints the launch command with sha + branch
out="$(bash "$SCRIPT" "$SPEC" --dry-run)"
[[ "$out" == *codex\ -m\ gpt-6.2-sol\ --cloud* ]] && ok "default is codex sol" || bad "default is not codex sol"
out="$(bash "$SCRIPT" "$SPEC" --claude --dry-run)"
[[ "$out" == python3\ -c\ * && "$out" == *claude\ --effort\ high\ --cloud* ]] && ok "dry-run pty launcher command, effort high" || bad "dry-run claude command: $out"
out="$(DISPATCH_EFFORT= bash "$SCRIPT" "$SPEC" --claude --dry-run)"
[[ "$out" == *claude\ --cloud* ]] && ok "DISPATCH_EFFORT= drops --effort" || bad "empty effort: $out"
out="$(bash "$SCRIPT" "$SPEC" --dry-run --codex)"
[[ "$out" != *--effort* ]] && ok "codex gets no --effort" || bad "codex effort: $out"
[[ "$out" == *"$SHA"* ]] && ok "dry-run includes SPEC-SHA" || bad "dry-run missing sha: $out"
[[ "$out" == *unit/UX-demo* ]] && ok "dry-run includes branch" || bad "dry-run missing branch: $out"
p="${out//\\/}"; [[ "$p" == *"git push -u origin unit/UX-demo"* && "$p" == *BLOCKED:* && "$p" != *'~/.claude/CLAUDE.md'* ]] && ok "prompt has push gate, repo rules" || bad "prompt: $out"
[[ "$p" == *"Never ask a human"* && "$p" == *QUESTION:* ]] &&
  ok "prompt directs questions to the orchestrator" || bad "question handling missing from prompt: $out"
[[ ! -e .artifacts/cloud-dispatch.log ]] && ok "dry-run writes no log" || bad "dry-run wrote log"

# 2. dry-run (codex path)
out="$(bash "$SCRIPT" "$SPEC" --codex --dry-run)"
[[ "$out" == python3\ -c\ * && "$out" == *codex\ -m\ gpt-6.2-sol\ --cloud* ]] && ok "dry-run codex command" || bad "dry-run codex command: $out"
set +e; err="$(bash "$SCRIPT" "$SPEC" --codex env_123 --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 2 && "$err" == *"--codex takes no argument"* ]] && ok "old --codex ENV_ID form rejected" || bad "old codex form: rc=$rc out=$err"

# 2b. branch header with trailing notes: branch is the first token only
EXTRA=.planning/units/UX-extra.md
printf '# UX extra (branch: unit/UX-extra, base = main con notas) - router ID x\n' > "$EXTRA"; git add "$EXTRA"; git commit -qm extra; git push -q 2>/dev/null
out="$(bash "$SCRIPT" "$EXTRA" --dry-run)"; p="${out//\\/}"
[[ "$p" == *"git push -u origin unit/UX-extra;"* || "$p" == *"git push -u origin unit/UX-extra\`"* || "$p" == *"branch unit/UX-extra,"* ]] && [[ "$p" != *"base = main"* ]] && ok "branch header notes ignored" || bad "branch with notes: $out"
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

# 6. non-dry launch via fake claude, no TTY (stdin </dev/null): logs session id
mkdir -p "$TMP/bin"
printf '#!/bin/sh\necho "launched session_TEST123 ok"\nsleep 60\n' > "$TMP/bin/fake-ok"
printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/fake-none"
chmod +x "$TMP/bin/fake-ok" "$TMP/bin/fake-none"
set +e; out="$(DISPATCH_CLAUDE_BIN="$TMP/bin/fake-ok" bash "$SCRIPT" "$SPEC" --claude </dev/null 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 0 && "$out" == *"session_TEST123 $SPEC"* ]] && ok "no-tty launch logs session id" || bad "no-tty launch: rc=$rc out=$out"
grep -q session_TEST123 .artifacts/cloud-dispatch.log && ok "log file has session id" || bad "log file missing id"

# 6b. child that ignores SIGTERM must not hang dispatch
printf '#!/bin/sh\ntrap "" TERM\necho "launched session_TERM1 ok"\nwhile :; do sleep 1; done\n' > "$TMP/bin/fake-stubborn"; chmod +x "$TMP/bin/fake-stubborn"
t0=$(date +%s); set +e; out="$(DISPATCH_CLAUDE_BIN="$TMP/bin/fake-stubborn" bash "$SCRIPT" "$SPEC" --claude </dev/null 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 0 && "$out" == *session_TERM1* && $(( $(date +%s) - t0 )) -lt 20 ]] && ok "TERM-ignoring child is killed, no hang" || bad "stubborn child: rc=$rc out=$out"

# 7. fake claude that prints nothing -> exit 1
set +e; err="$(DISPATCH_CLAUDE_BIN="$TMP/bin/fake-none" bash "$SCRIPT" "$SPEC" --claude </dev/null 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 1 ]] && ok "no session id -> exit 1" || bad "no id: rc=$rc out=$err"

# Codex launches in a PTY and logs a marker in place of a session id.
cat > "$TMP/bin/fake-codex-ok" <<'SH'
#!/bin/sh
if [ ! -t 0 ] || [ "$#" -ne 4 ] || [ "$1" != -m ] || [ "$3" != --cloud ]; then
  echo "Error: expected -m MODEL --cloud and a prompt in a PTY"
  exit 1
fi
echo "☁️ Codex Cloud"
echo "junk from the Codex TUI"
exec sleep 60
SH
printf '#!/bin/sh\necho "Error: cloud launch failed"\n' > "$TMP/bin/fake-codex-error"
printf '#!/bin/sh\nexec sleep 60\n' > "$TMP/bin/fake-codex-quiet"
chmod +x "$TMP/bin/fake-codex-ok" "$TMP/bin/fake-codex-error" "$TMP/bin/fake-codex-quiet"
set +e; out="$(DISPATCH_CODEX_WAIT=1 DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-ok" bash "$SCRIPT" "$SPEC" --codex </dev/null)"; rc=$?; set -e
[[ "$rc" -eq 0 &&
   "$out" == *"codex-cloud $SPEC"* ]] && ok "Codex launch markers confirmed at timeout" || bad "Codex launch: rc=$rc out=$out"
[[ "$out" != *$'\n'* && "$out" != *"junk"* && "$out" =~ ^-\ .*\ codex-cloud\ .*UX-demo\.md$ ]] &&
  ok "Codex success stdout is one dispatch line" || bad "Codex success stdout: $out"
grep -qE "^- [^ ]+ codex-cloud $SPEC$" .artifacts/cloud-dispatch.log &&
  ok "Codex launch logs marker and spec" || bad "Codex log entry missing"
cat > "$TMP/bin/fake-codex-osc" <<'SH'
#!/bin/sh
printf '\033]0;Error: x\007☁️ Codex Cloud\n'
exec sleep 60
SH
printf '#!/bin/sh\necho "☁️ Codex Cloud"\n' > "$TMP/bin/fake-codex-eof"
chmod +x "$TMP/bin/fake-codex-osc" "$TMP/bin/fake-codex-eof"
set +e
out="$(DISPATCH_CODEX_WAIT=1 DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-osc" bash "$SCRIPT" "$SPEC" --codex)"
rc=$?
set -e
[[ "$rc" -eq 0 && "$out" != *$'\n'* && "$out" =~ ^-\ .*\ codex-cloud\ .*UX-demo\.md$ ]] &&
  ok "Codex ignores OSC title errors at timeout" || bad "Codex OSC title: rc=$rc out=$out"
printf '#!/bin/sh\nprintf "\\033]0;\\342\\240\\270 \\342\\230\\201\\357\\270\\217 Task | repo\\007"\nexec sleep 60\n' > "$TMP/bin/fake-codex-title"
chmod +x "$TMP/bin/fake-codex-title"
set +e; out="$(DISPATCH_CODEX_WAIT=1 DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-title" bash "$SCRIPT" "$SPEC" --codex 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 0 ]] && ok "Codex markers only in OSC title (real codex) confirm launch" || bad "Codex OSC-only markers: rc=$rc out=$out"

set +e
out="$(DISPATCH_CODEX_WAIT= DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-eof" bash "$SCRIPT" "$SPEC" --codex)"
rc=$?
set -e
[[ "$rc" -eq 0 && "$out" != *$'\n'* && "$out" =~ ^-\ .*\ codex-cloud\ .*UX-demo\.md$ ]] &&
  ok "Empty Codex wait uses the default" || bad "empty Codex wait: rc=$rc out=$out"

log_before="$(cat .artifacts/cloud-dispatch.log)"
set +e; err="$(DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-error" bash "$SCRIPT" "$SPEC" --codex 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 1 && "$err" == *"Error: cloud launch failed"* &&
   "$(cat .artifacts/cloud-dispatch.log)" == "$log_before" ]] &&
  ok "Codex Error output fails without logging" || bad "Codex error: rc=$rc out=$err"
set +e; err="$(DISPATCH_CODEX_WAIT=1 DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-quiet" bash "$SCRIPT" "$SPEC" --codex 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 1 && "$err" == *"No Codex Cloud launch confirmation captured"* &&
   "$(cat .artifacts/cloud-dispatch.log)" == "$log_before" ]] &&
  ok "Silent Codex client times out without logging" || bad "Codex timeout: rc=$rc out=$err"

printf '#!/bin/sh\ntouch "$DISPATCH_TEST_MARKER"\n' > "$TMP/bin/fake-codex-marker"
chmod +x "$TMP/bin/fake-codex-marker"
set +e
err="$(DISPATCH_CODEX_WAIT=abc DISPATCH_CODEX_BIN="$TMP/bin/fake-codex-marker" \
  DISPATCH_TEST_MARKER="$TMP/codex-started" bash "$SCRIPT" "$SPEC" --codex 2>&1)"
rc=$?
set -e
[[ "$rc" -eq 2 && "$err" == "DISPATCH_CODEX_WAIT must be a positive number" &&
   ! -e "$TMP/codex-started" ]] &&
  ok "Invalid Codex wait rejected before launch" || bad "invalid wait: rc=$rc out=$err"

# 8. branch not under unit/ -> exit 2
NU=.planning/units/UX-nounit.md
printf '# nu (branch: feature/x)\n' > "$NU"; git add "$NU"; git commit -qm nu; git push -q 2>/dev/null
set +e; err="$(bash "$SCRIPT" "$NU" --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 2 ]] && ok "non-unit/ branch refused (exit 2)" || bad "non-unit: rc=$rc out=$err"

# 9. remote unit branch newer than spec -> exit 4; --force overrides; older -> ok
spec_t="$(git log -1 --format=%ct -- "$SPEC")"
git checkout -q -b unit/UX-demo
GIT_COMMITTER_DATE="@$((spec_t - 100)) +0000" git commit -q --allow-empty -m old
git push -q origin unit/UX-demo 2>/dev/null; git checkout -q -
set +e; err="$(bash "$SCRIPT" "$SPEC" --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 0 ]] && ok "remote branch older than spec -> allowed" || bad "older remote: rc=$rc out=$err"
git checkout -q unit/UX-demo
GIT_COMMITTER_DATE="@$((spec_t + 100)) +0000" git commit -q --allow-empty -m new
git push -q origin unit/UX-demo 2>/dev/null
git checkout -q -
set +e; err="$(bash "$SCRIPT" "$SPEC" --dry-run 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 4 ]] && ok "re-dispatch of pushed branch refused (exit 4)" || bad "dedupe: rc=$rc out=$err"
set +e; err="$(bash "$SCRIPT" "$SPEC" --dry-run --force 2>&1)"; rc=$?; set -e
[[ "$rc" -eq 0 ]] && ok "--force overrides dedupe" || bad "force: rc=$rc out=$err"

# 10. --status: PUSHED / STALLED / WAITING, entries older than 48h skipped
for b in UX-stall UX-wait UX-old; do printf '# %s (branch: unit/%s)\n' "$b" "$b" > ".planning/units/$b.md"; done
iso() { python3 -c 'import sys,time; print(time.strftime("%Y-%m-%dT%H:%M:%SZ",time.gmtime(time.time()-int(sys.argv[1]))))' "$1"; }  # no GNU date -d (macOS)
{ echo "- $(iso 600) codex-cloud $SPEC"; echo "- $(iso 3600) session_B .planning/units/UX-stall.md"
  echo "- $(iso 300) session_C .planning/units/UX-wait.md"; echo "- $(iso 200000) session_D .planning/units/UX-old.md"; } > .artifacts/cloud-dispatch.log
set +e; out="$(bash "$SCRIPT" --status 2>&1)"; rc=$?; set -e
rsha="$(git ls-remote origin refs/heads/unit/UX-demo | awk '{print $1}')"
[[ "$rc" -eq 0 && "$out" == *"PUSHED unit/UX-demo $rsha"* ]] && ok "--status PUSHED" || bad "status pushed: rc=$rc out=$out"
[[ "$out" == *"STALLED unit/UX-stall 60"* ]] && ok "--status STALLED" || bad "status stalled: $out"
[[ "$out" == *"WAITING unit/UX-wait 5"* ]] && ok "--status WAITING" || bad "status waiting: $out"
[[ "$out" != *UX-old* && $(printf '%s\n' "$out" | wc -l) -eq 3 ]] && ok "--status skips >48h" || bad "status old: $out"

echo "- $(iso 120) codex-cloud .planning/units/UX-stall.md" >> .artifacts/cloud-dispatch.log
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-stall"')" == "WAITING unit/UX-stall 2" ]] &&
  ok "--status uses only the latest entry per branch" || bad "status duplicate: $out"

git clone -q -b unit/UX-demo "$TMP/remote.git" "$TMP/builder"
git -C "$TMP/builder" -c user.name=test -c user.email=t@example.com commit -q --allow-empty \
  -m 'BLOCKED: no secret'
git -C "$TMP/builder" push -q
rsha="$(git -C "$TMP/builder" rev-parse HEAD)"
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-demo"')" == "BLOCKED unit/UX-demo $rsha no secret" ]] &&
  ok "--status BLOCKED" || bad "status blocked: $out"

git -C "$TMP/builder" -c user.name=test -c user.email=t@example.com commit -q --allow-empty \
  -m 'QUESTION: which db? DEFAULT: sqlite'
git -C "$TMP/builder" push -q
rsha="$(git -C "$TMP/builder" rev-parse HEAD)"
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-demo"')" == "QUESTION unit/UX-demo $rsha which db? DEFAULT: sqlite" ]] &&
  ok "--status QUESTION" || bad "status question: $out"

# 11. SILENT: pushed, not READY, quiet >20 min; logs from another worktree are read too
git clone -q -b unit/UX-demo "$TMP/remote.git" "$TMP/b2"
GIT_COMMITTER_DATE="@$(( $(date +%s) - 3000 )) +0000" git -C "$TMP/b2" -c user.name=test -c user.email=t@example.com \
  commit -q --allow-empty -m 'STATUS: step 1'
git -C "$TMP/b2" push -q -f
git worktree add -q "$TMP/wt 2" HEAD 2>/dev/null  # a space in the path must not drop its log
mkdir -p "$TMP/wt 2/.artifacts"; mv .artifacts/cloud-dispatch.log "$TMP/wt 2/.artifacts/"
echo "- $(iso 3600) session_E $SPEC" > "$TMP/wt 2/.artifacts/cloud-dispatch.log"
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-demo"')" == "SILENT unit/UX-demo 50" ]] &&
  ok "--status SILENT from another worktree's log" || bad "status silent: $out"
git -C "$TMP/b2" -c user.name=test -c user.email=t@example.com commit -q --allow-empty -m 'READY: done'
git -C "$TMP/b2" push -q
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-demo" {print $1}')" == "PUSHED" ]] &&
  ok "--status READY is not SILENT" || bad "status ready: $out"

git -C "$TMP/b2" push -q origin HEAD:main -f
out="$(bash "$SCRIPT" --status)"
[[ "$out" != *unit/UX-demo* ]] && ok "--status skips a branch already in main" || bad "status landed: $out"

# 12. STRANDED: builder pushed to <branch>-old-<sha> after the latest dispatch, nothing newer on <branch>
printf '# UX-str (branch: unit/UX-str)\n' > .planning/units/UX-str.md
git -C "$TMP/b2" checkout -q -b str
GIT_COMMITTER_DATE="@$(( $(date +%s) - 3000 )) +0000" git -C "$TMP/b2" -c user.name=test -c user.email=t@example.com \
  commit -q --allow-empty -m 'STATUS: step 1'
git -C "$TMP/b2" push -q origin str:refs/heads/unit/UX-str
GIT_COMMITTER_DATE="@$(( $(date +%s) - 1200 )) +0000" git -C "$TMP/b2" -c user.name=test -c user.email=t@example.com \
  commit -q --allow-empty -m 'STATUS: step 2'
git -C "$TMP/b2" push -q origin str:refs/heads/unit/UX-str-old-abcd1234
echo "- $(iso 3600) session_F .planning/units/UX-str.md" > .artifacts/cloud-dispatch.log
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-str" {print $1, $3}')" == "STRANDED unit/UX-str-old-abcd1234" ]] &&
  ok "--status STRANDED on a newer -old- push" || bad "status stranded: $out"
echo "- $(iso 10) session_G .planning/units/UX-str.md" >> .artifacts/cloud-dispatch.log
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-str" {print $1}')" == "PUSHED" ]] &&
  ok "--status not STRANDED after a newer --force dispatch" || bad "status re-dispatched: $out"

git -C "$TMP/b2" checkout -q -b str2 str
git -C "$TMP/b2" -c user.name=test -c user.email=t@example.com commit -q --allow-empty -m 'QUESTION: which? DEFAULT: a'
git -C "$TMP/b2" push -q -f origin str2:refs/heads/unit/UX-str
GIT_COMMITTER_DATE="@$(( $(date +%s) + 60 )) +0000" git -C "$TMP/b2" -c user.name=test -c user.email=t@example.com \
  commit -q --allow-empty -m 'STATUS: later old push'
git -C "$TMP/b2" push -q -f origin str2:refs/heads/unit/UX-str-old-abcd1234
out="$(bash "$SCRIPT" --status)"
[[ "$(printf '%s\n' "$out" | awk '$2=="unit/UX-str" {print $1}')" == "QUESTION" ]] &&
  ok "--status STRANDED never hides a QUESTION" || bad "status question kept: $out"

[[ "$fail" -eq 0 ]] && echo "ALL PASS" || { echo "SOME FAILED"; exit 1; }
