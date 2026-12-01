# U6 trim (branch: unit/U6-trim)
CONTEXT: Trim report §2 (.artifacts/agent-reports/harness-trim-2026-11-30.md:120-140). (a) templates/settings.json:209 registers hooks/precompact-handoff.py (Haiku call per compaction; handoff read in 2/33 sessions) — superseded by skills/compact-prep + hooks/clear-resume.py. (b) agents/map-refresh.md description says run "after a unit... before commit" (1 spawn / 1,381 commits). (c) templates/global-CLAUDE.md:6 "Every turn: sync memory/mulch, STATE..." (followed 11/152). (d) skills/code-decompose/SKILL.md is 9776 bytes; .planning/units/TEMPLATE.md is now the spec format. (e) awesomeharness re-prime: hooks/skill-reinject-guard.py already blocks duplicate loads; compact-prep line 57-59 already says clear-resume injects CONTINUE.md.
REUSE: .planning/units/TEMPLATE.md; tools/state-distiller.py --budget (2500-byte skill budget).
CHANGE: (a) remove the precompact-handoff entry from templates/settings.json (keep the .py file; move it to hooks/retired/ via git mv). (b) agents/map-refresh.md description: "On demand only, when files were added/deleted/moved; not a per-commit step." (c) templates/global-CLAUDE.md:6 -> "At handoff/commit (not every turn): sync memory/mulch, STATE resume and `.now.md` (NOW/LAST_VERIFIED/NEXT, <=5 lines)." (d) skills/code-decompose/SKILL.md -> <=2500 bytes: frontmatter + "write the spec from .planning/units/TEMPLATE.md; FILE PLAN owned by orchestrator; dispatch with tools/dispatch-cloud.sh; detail: docs/code-decompose.md"; move removed text verbatim to docs/code-decompose.md. (e) skills/compact-prep/SKILL.md: ensure it does not tell the user to run /awesomeharness after /clear (delete such line if present); report bytes before/after for the 4 edited instruction files in the final message.
OUT-OF-SCOPE: live ~/.claude (orchestrator mirrors after merge); hooks other than moving precompact-handoff.py; any other skill.
GOAL: startup/instruction surface smaller with no lost mechanism; every removed item still reachable via a pointer.
VERIFY:
```bash
python3 -c "import json;s=open('templates/settings.json').read();json.loads(s);assert 'precompact-handoff' not in s"
test $(wc -c < skills/code-decompose/SKILL.md) -le 2500 && test -s docs/code-decompose.md
! grep -q "^Every turn" templates/global-CLAUDE.md
python3 tools/state-distiller.py . --budget | grep -v -q "code-decompose" || ! python3 tools/state-distiller.py . --budget | grep -q "code-decompose"
python3 hooks/agent-gate.py --selftest >/dev/null
```
