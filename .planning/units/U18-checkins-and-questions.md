# U18 checkins-and-questions (branch: unit/U18-checkins-and-questions)
CONTEXT: .artifacts/agent-reports/workflow-bottlenecks.md: top sink = cloud work reported "running" with no check (~650 min/wk exposure); permission/clarification waits ~230 min. skills/awesomeharness/SKILL.md (<=2500 B) step 4 dispatches but never checks back. docs/scope-to-atoms.md (113 lines) has OPEN-QUESTIONS but no rule for asking Ro.
REUSE: docs/scope-to-atoms.md, skills/awesomeharness/SKILL.md, `dispatch-cloud.sh --status` (being added by U17; reference it by name).
CHANGE:
1. skills/awesomeharness/SKILL.md step 4: append "Same turn: dispatch every independent unit, then arm a watcher (Monitor on `dispatch-cloud.sh --status`, 30-min re-arm); STALLED -> ping, then re-dispatch. Never report 'running' without a check." Stay <=2500 bytes (trim wording, drop no rule).
2. docs/scope-to-atoms.md Unknowns section: add "Ask Ro in one batch (AskUserQuestion, <=4 questions, options with a recommended default) before specs; research-only unknowns go to parallel read-only subagents." Stay <=120 lines.
OUT-OF-SCOPE: tools/, hooks/, ~/.claude live copies.
GOAL: the loop itself requires parallel dispatch + a watcher + batched questions.
VERIFY:
```bash
test $(wc -c < skills/awesomeharness/SKILL.md) -le 2500
grep -q -- '--status' skills/awesomeharness/SKILL.md && grep -qi 'watcher' skills/awesomeharness/SKILL.md
for k in Ponytail verify-run audit-prompt trellis Never: SCOPE-TEMPLATE; do grep -q "$k" skills/awesomeharness/SKILL.md || exit 1; done
grep -q 'AskUserQuestion' docs/scope-to-atoms.md && test $(wc -l < docs/scope-to-atoms.md) -le 120
```
