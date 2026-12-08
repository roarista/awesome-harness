# U13 scope-to-atoms (branch: unit/U13-scope-to-atoms)
CONTEXT: skills/awesomeharness/SKILL.md step 2 jumps from "Ponytail first" straight to a TEMPLATE spec (CONTEXT/CHANGE/GOAL/VERIFY). Ro wants the Clyde method first: ~/Downloads/Consulting/Clyde&Co-Litigio/proceso-seguros/ (00-index + numbered files; every claim sourced; inference tagged; 10-preguntas-abiertas holds unknowns). Not in the cloud clone; summary: scope broad (every constraint, file, actor, source) -> abstract steps -> decompose each step until every leaf can be explained in plain words; a leaf that can't be explained is researched (or asked) before any code.
REUSE: .planning/units/TEMPLATE.md (unit spec stays the leaf output), skills/code-decompose/SKILL.md + docs/code-decompose.md (FILE PLAN, DAG), docs/ for detail (skill files must stay <=2500 bytes per tools/state-distiller.py --budget).
CHANGE:
1. NEW docs/scope-to-atoms.md (<=120 lines): the method. Sections: Scope (inventory: goal, constraints, files via graphify/rg, actors/consumers, sources, with each item sourced as file:line, command output, or "Ro said <date>"; inference tagged [inferred]); Decompose (tree: abstract step -> sub-steps -> atoms; an atom = explainable in <=3 plain sentences naming its inputs/outputs/files; stop rule); Unknowns (OPEN-QUESTIONS list; each = research task or question for Ro; any open item on a leaf blocks that leaf's unit); Exit (each atom or small atom group becomes one TEMPLATE unit). Include a short worked example from this repo (e.g. the cloud-dispatch nudge).
2. NEW .planning/units/SCOPE-TEMPLATE.md (<=40 lines): fill-in skeleton: INDEX / SOURCES / CONSTRAINTS / FILES / TREE / OPEN-QUESTIONS / UNITS.
3. EDIT skills/awesomeharness/SKILL.md: insert one step between 1 and 2: "Scope to atoms (non-trivial work): fill .planning/units/SCOPE-TEMPLATE.md per docs/scope-to-atoms.md; no unit spec while its leaf has an open question." Renumber. File must stay <=2500 bytes (trim wording elsewhere if needed, no rule removed).
4. EDIT skills/code-decompose/SKILL.md: one line saying entry requires a finished scope doc for non-trivial work.
OUT-OF-SCOPE: ~/.claude live copies (orchestrator mirrors after audit), codex/ mirror, hooks, tools/.
GOAL: /awesomeharness forces broad scope + decomposition to explainable atoms + resolved open questions before any unit spec, with detail in docs and skills under budget.
VERIFY:
```bash
test -f docs/scope-to-atoms.md && test -f .planning/units/SCOPE-TEMPLATE.md
[ $(wc -l < docs/scope-to-atoms.md) -le 120 ] && [ $(wc -l < .planning/units/SCOPE-TEMPLATE.md) -le 40 ]
[ $(wc -c < skills/awesomeharness/SKILL.md) -le 2500 ]
grep -q 'SCOPE-TEMPLATE' skills/awesomeharness/SKILL.md && grep -q 'scope' skills/code-decompose/SKILL.md
for k in INDEX SOURCES CONSTRAINTS FILES TREE OPEN-QUESTIONS UNITS; do grep -q "$k" .planning/units/SCOPE-TEMPLATE.md || echo MISSING $k; done
grep -c -E 'Ponytail|verify-run|audit-prompt|trellis|Never:' skills/awesomeharness/SKILL.md   # expect 5
python3 tools/state-distiller.py . --budget | grep -E 'awesomeharness|code-decompose' ; echo "(expect no PRUNE lines above)"
```
