---
name: awesomeharness
description: Ro's coding loop. Use on $awesomeharness or any build, refactor, audit.
---
Args = resume point, else STATE_CURRENT.md, no archives. Scoped reads: graphify/semgrep/rg; l1.py/skeleton.py before bodies.

1. Ponytail: prove REUSE/ADAPT/REJECT on live files; STOP if covered.
2. Spec from .planning/units/TEMPLATE.md; VERIFY must be able to fail; builders stop on unplanned files/budget overruns; commit, push.
3. `route-model.sh "<task>"`; obey its DISPATCH/AGENT lines. One unit/builder, own unit/ branch; max 5 parallel.
4. `verify-run.sh <spec>`, then a cross-family auditor fed `audit-prompt.sh <spec>`.
CRITICAL: loss/security/secrets/money. HIGH: wrong normal path/invented API/unmet GOAL. MEDIUM: edge input/I/O/untested risky branch/unfailable test. LOW: style.
REJECT: CRITICAL/HIGH, MEDIUM in money/auth/secrets/data-loss/prod data, or missing/failing VERIFY. PASS WITH FIXES: other MEDIUM/LOW. PASS: only <=LOW. Fix every item or record why not; re-audit rejects (new report file).
5. Merge; verify-run on main; commit; ml record; .now.md; push. `state-distiller.py . --budget`. Out-of-scope: propose only. Handoff: $compact-prep then /clear.

Gates: docs/quality-gates.md; TS: trellis audit (exit 2 rejects). Reports: .artifacts/agent-reports/<task>.md, <=8-line return.

Never: source >200 lines (shrink touched; bypass: Ro's yes); erase others' dirty work (force/reset/clean/stash/restore); unauthorized spend/prod mutation/messages/destruction.
