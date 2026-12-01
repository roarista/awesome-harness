# U10 codex-decompose-trim (branch: unit/U10-codex-decompose-trim)
CONTEXT: codex/skills/code-decompose/SKILL.md is 6285 bytes (> 2500 budget in tools/state-distiller.py --budget). U6 already shrank the Claude edition skills/code-decompose/SKILL.md to 1225 bytes with detail moved to docs/code-decompose.md.
REUSE: skills/code-decompose/SKILL.md as the shape; docs/code-decompose.md as the detail home.
CHANGE: codex/skills/code-decompose/SKILL.md -> <=2500 bytes, same frontmatter name/description, Codex-specific wording kept ($awesomeharness, codex agents), pointing to .planning/units/TEMPLATE.md and docs/code-decompose.md. Any Codex-only detail not already in docs/code-decompose.md goes verbatim under a new "## Codex edition notes" heading at the end of docs/code-decompose.md.
OUT-OF-SCOPE: skills/code-decompose (Claude edition), any other skill, ~/.codex live copy.
GOAL: Codex decompose skill under budget with no lost content.
VERIFY:
```bash
test $(wc -c < codex/skills/code-decompose/SKILL.md) -le 2500
head -5 codex/skills/code-decompose/SKILL.md | grep -q "^name: code-decompose"
! python3 tools/state-distiller.py . --budget | grep -q "codex/skills/code-decompose"
bash tests/test_codex_install.sh
```
