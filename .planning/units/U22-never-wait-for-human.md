# U22 never-wait-for-human (branch: unit/U22-never-wait-for-human)
CONTEXT: Ro 2026-12-08: builders (cloud and local subagents) sometimes stop and wait for a human. Rule: they never ask Ro; they decide reversible questions themselves and send real questions to the orchestrator (main session on Ro's Mac), which answers. Today: tools/dispatch-cloud.sh:120 PROMPT only says "If blocked ... BLOCKED: <reason>"; `--status` (:50-66) prints PUSHED/STALLED/WAITING and cannot tell a finished branch from one that stopped on a question. hooks/subagent-rules.py R{} (:11-20) has no rule about questions; builder block is 729 B, selftest caps it at 900 B (:55).
REUSE: `--status` loop and `remote` ls-remote output; tests/test_dispatch_cloud.sh temp repo + bare remote pattern (push commits to the bare remote to simulate a builder); subagent-rules.py R/PICK/selftest.
CHANGE (only these 3 files):
1. tools/dispatch-cloud.sh PROMPT: add, verbatim: "Never ask a human or wait for one: no questions, no approval requests, never end a turn waiting for input. For an open question pick the most reversible option, write ASSUMPTION: <choice> in the commit message, and keep going. Only if you cannot continue at all (needs a secret, paid spend, production access, or the spec contradicts itself): commit, push, and make the last commit message start with QUESTION: <one question> DEFAULT: <what you would do>. The orchestrator answers in the spec and re-dispatches."
2. tools/dispatch-cloud.sh `--status`: for a PUSHED branch, read the tip commit message (fetch `refs/heads/<br>` only if `git cat-file -e <sha>` fails; on fetch failure keep printing PUSHED). If the message contains a line starting `QUESTION:` print `QUESTION <branch> <sha> <rest of that line>`; else if a line starts `BLOCKED:` print `BLOCKED <branch> <sha> <rest>`; else unchanged `PUSHED <branch> <sha>`. Keep one line per branch, bash-3.2 safe, file <=200 lines; update header comment.
3. hooks/subagent-rules.py: new rule for BUILD and AUDIT blocks: "Never ask Ro or wait for a human. Open question: take the most reversible option, note ASSUMPTION:, continue. Truly blocked: stop and return QUESTION: <q> DEFAULT: <d> to the orchestrator." Raise the selftest cap to 1000 bytes; add a selftest check that both blocks contain "QUESTION:".
4. tests/test_dispatch_cloud.sh: cases that fail on today's code: dry-run prompt contains "Never ask a human" and "QUESTION:"; a branch whose tip commit says "QUESTION: which db? DEFAULT: sqlite" -> `--status` prints a line starting `QUESTION unit/...` containing "which db?"; a tip with "BLOCKED: no secret" -> `BLOCKED ...`; a normal tip -> still `PUSHED`.
OUT-OF-SCOPE: Claude/Codex launch mechanics, refusal logic, skills/, docs/, ~/.claude live copies, any other file.
GOAL: every cloud builder prompt and every local builder/auditor subagent is told never to wait for a human; `--status` surfaces QUESTION/BLOCKED so the orchestrator's watcher sees it.
VERIFY:
```bash
bash tests/test_dispatch_cloud.sh            # ALL PASS, count > 31
python3 hooks/subagent-rules.py --selftest   # all PASS, exit 0
test $(wc -l < tools/dispatch-cloud.sh) -le 200 && test $(wc -l < hooks/subagent-rules.py) -le 200
/bin/bash -n tools/dispatch-cloud.sh
```
