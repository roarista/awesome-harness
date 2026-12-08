# U21 dispatch-polish (branch: unit/U21-dispatch-polish)
CONTEXT: tools/dispatch-cloud.sh (168 lines) after U20. Three LOW/MEDIUM leftovers from .artifacts/agent-reports/u20-codex-cloud-dispatch-audit.md: (a) codex success path echoes the whole raw TUI capture (:156-157, and PY :135 `sys.stdout.write(output)`); (b) a non-numeric DISPATCH_CODEX_WAIT makes `float()` raise at PY :121, which runs AFTER `pty.fork()` at :114, so python dies with a traceback and the forked codex child is never killed; (c) `--status` (:50-59) prints one line per log entry, so a spec dispatched twice is listed twice. Scripts run under macOS /bin/bash 3.2 too: no associative arrays, no `tac`.
REUSE: tests/test_dispatch_cloud.sh fake-binary pattern (DISPATCH_CODEX_BIN, DISPATCH_CODEX_WAIT, temp git repo + bare remote); existing PY launcher; `spec_branch`/`age_s` helpers.
CHANGE (only these two files):
1. tools/dispatch-cloud.sh
   a. Codex success: print no raw capture. Stdout on success is exactly the existing log line `- <ts> codex-cloud <spec>` (Claude path unchanged). On failure keep printing the capture to stderr, ANSI-stripped, last 40 lines max.
   b. Validate DISPATCH_CODEX_WAIT in bash right after argument parsing, when --codex is set (before any refusal check; dry-run included): must match `^[0-9]+([.][0-9]+)?$` and be > 0, else `echo "DISPATCH_CODEX_WAIT must be a positive number" >&2; exit 2`. Also move the PY wait parse above `pty.fork()` so no child is ever forked when parsing fails.
   c. `--status`: one line per branch, using only the newest log entry for that branch (log order = time order). Output format unchanged. Bash-3.2 safe (awk is fine).
   Keep <=200 lines; update header comment if behaviour text changes.
2. tests/test_dispatch_cloud.sh: add cases that FAIL on today's code: codex success stdout is a single line matching `^- .* codex-cloud .*UX-demo.md$` (fake client prints the ☁️ marker plus junk text that must not appear); DISPATCH_CODEX_WAIT=abc -> rc 2 with the message and no python traceback, and the fake codex bin was never executed (fake bin touches a marker file); a spec logged twice -> `--status` prints exactly one line for its branch.
FIX ROUND 1 (Claude audit PASS WITH FIXES, 2 LOW; continue on the existing branch): (1) tests: add a fake codex that prints an OSC title containing "Error:" (e.g. `\033]0;Error: x\007`) plus the ☁️ marker and stays open past the wait -> assert rc 0 and single log line; must fail if the OSC alternative is dropped from the strip regex. (2) tools/dispatch-cloud.sh: empty DISPATCH_CODEX_WAIT ("") means default 25 (as before U21), in both the bash check and the PY parse; add a test for it.
OUT-OF-SCOPE: Claude launch path, PROMPT text, refusal logic, hooks/, ~/.claude live copies, any other file.
GOAL: Codex dispatch output is one status line; bad wait value is rejected before any process starts; --status has one line per branch. All 26 existing tests still pass.
VERIFY:
```bash
bash tests/test_dispatch_cloud.sh            # all PASS, exit 0, count > 26
test $(wc -l < tools/dispatch-cloud.sh) -le 200
DISPATCH_CODEX_WAIT=abc bash tools/dispatch-cloud.sh .planning/units/U21-dispatch-polish.md --codex --dry-run; test $? -eq 2
bash -n tools/dispatch-cloud.sh && /bin/bash -n tools/dispatch-cloud.sh
```
