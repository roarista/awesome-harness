# U17 dispatch-push-gate (branch: unit/U17-dispatch-push-gate)
CONTEXT: .artifacts/agent-reports/cloud-stall-diagnosis.md: 4/17 cloud builders never pushed. tools/dispatch-cloud.sh:55 PROMPT ends "Finish by printing the VERIFY output" (no push gate) and says "Rules: ~/.claude/CLAUDE.md" (absent in cloud clone). No dedupe; no way to see status.
REUSE: tools/dispatch-cloud.sh existing checks; tests/test_dispatch_cloud.sh (fake binaries via DISPATCH_CLAUDE_BIN).
CHANGE: tools/dispatch-cloud.sh only (+ tests/test_dispatch_cloud.sh):
1. PROMPT: "Rules: the repo's CLAUDE.md or .claude/CLAUDE.md if present." and "You are done only after `git push -u origin $BRANCH` succeeds; then print the pushed SHA and the VERIFY output. If blocked, commit what you have, push, and put BLOCKED: <reason> in the last commit message."
2. Refuse (exit 2) if BRANCH does not start with `unit/`.
3. Refuse (exit 4) if `git ls-remote origin refs/heads/$BRANCH` already exists and its commit is newer than the spec's last commit, unless --force.
4. New `--status` mode (no spec arg): for each line of .artifacts/cloud-dispatch.log from the last 48h, print `PUSHED <branch> <sha>` / `STALLED <branch> <minutes>` (>30 min, no remote branch) / `WAITING <branch> <minutes>`, using `git ls-remote` (one call). Exit 0.
Keep file <=200 lines.
FIX ROUND 1: on macOS (BSD date) tests/test_dispatch_cloud.sh fails ("usage: date ..."; status pushed/stalled/waiting/old all FAIL). Parse and compare timestamps with python3 (stdlib), not `date -d`; must pass on both macOS and Linux. Continue on the existing branch.
OUT-OF-SCOPE: --codex path behaviour, route-model.sh, ~/.claude live copy.
GOAL: every cloud builder is told push = done, re-dispatch is deduped, and `dispatch-cloud.sh --status` shows which builders stalled.
VERIFY:
```bash
bash tests/test_dispatch_cloud.sh
grep -q 'git push -u origin' tools/dispatch-cloud.sh && ! grep -q 'Rules: ~/.claude/CLAUDE.md' tools/dispatch-cloud.sh
tools/dispatch-cloud.sh --status | grep -E '^(PUSHED|STALLED|WAITING) ' >/dev/null
test $(wc -l < tools/dispatch-cloud.sh) -le 200
```
