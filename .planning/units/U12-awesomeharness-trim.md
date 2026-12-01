# U12 awesomeharness-trim (branch: unit/U12-awesomeharness-trim)
CONTEXT: skills/awesomeharness/SKILL.md is 2341 B and codex/skills/awesomeharness/SKILL.md 2198 B. Tools now enforce parts of the prose: verify-run.sh (receipts), audit-prompt.sh (checklist + out-of-plan files), pre-commit (COMMITTABLE vs VERIFIED, .now.md), route-model.sh (DISPATCH line, U11). Ro 2026-12-01: keep it simple, keep rules and testability.
REUSE: current text; .planning/units/TEMPLATE.md.
CHANGE: rewrite the BODY of both files (keep each frontmatter byte-identical) to <=1300 B each, Codex edition using `$awesomeharness`/Codex wording where the current one does. Required content, nothing else:
- Args = resume point, else STATE_CURRENT.md. Scoped reads; graphify / semgrep / rg; l1.py + skeleton.py before bodies.
- 1 Ponytail: prove REUSE/ADAPT/REJECT on live files; STOP if covered.
- 2 Spec from .planning/units/TEMPLATE.md; VERIFY must be able to fail; commit + push it.
- 3 `route-model.sh "<task>"`; obey its DISPATCH/AGENT lines; one unit per builder on its own unit/ branch; max 5 parallel.
- 4 `verify-run.sh <spec>`, then a distinct cross-family auditor given `audit-prompt.sh <spec>`. Severity scale and verdict rule exactly as today (CRITICAL/HIGH/MEDIUM/LOW; REJECT/PASS WITH FIXES/PASS). Fix every item or record why not; re-audit rejects in a new report file.
- 5 Merge, verify-run on main, commit, ml record, .now.md, push; state-distiller --budget; handoff /compact-prep then /clear.
- Gates line: docs/quality-gates.md; TS trellis audit (exit 2 rejects). Reports .artifacts/agent-reports/<task>.md, <=8-line return.
- Never line: unchanged meaning (200-line cap, no erasing others' dirty work, no unauthorized spend/prod/messages/destruction).
OUT-OF-SCOPE: ~/.claude and ~/.codex live copies (orchestrator mirrors), any other file.
GOAL: same rules, ~half the bytes, pointing at the tools that enforce them.
VERIFY:
```bash
test $(wc -c < skills/awesomeharness/SKILL.md) -le 1500 && test $(wc -c < codex/skills/awesomeharness/SKILL.md) -le 1500
for f in skills/awesomeharness/SKILL.md codex/skills/awesomeharness/SKILL.md; do for k in TEMPLATE.md route-model.sh verify-run.sh audit-prompt.sh CRITICAL "PASS WITH FIXES" quality-gates.md compact-prep "200"; do grep -q "$k" $f || { echo "missing $k in $f"; exit 1; }; done; done
diff <(git show origin/main:skills/awesomeharness/SKILL.md | sed -n '1,/^---$/{p;}' | head -4) <(sed -n 1,4p skills/awesomeharness/SKILL.md)
bash tests/test_codex_install.sh
```
