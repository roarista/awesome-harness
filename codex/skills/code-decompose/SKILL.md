---
name: code-decompose
description: "Decompose a code change into small verifiable units before writing it, then build and self-audit each. Use for any change beyond one line."
---

# code-decompose (Codex edition)

Steps 4-6 of THE PROCEDURE (`$awesomeharness`, `~/.codex/AGENTS.md`). Entry: `codebase-first` already returned a BUILD gate + the residual gap. If not, run it first — do not re-discover here.

1. **Write the spec from `.planning/units/TEMPLATE.md`** — one file per unit under `.planning/units/`: CONTEXT (file:line), REUSE, CHANGE, OUT-OF-SCOPE, GOAL, VERIFY (concrete commands, defined before execution), after-edges. A unit without a concrete VERIFY is not ready. If the gate is STOP or PLAN, return that instead of units.
2. **FILE PLAN first** — `wc -l` each touched/created file, table `path | responsibility | public interface | lines now -> budget (<=200)`. Over-budget files get a move-only split unit first. CHANGE names only FILE PLAN paths; a builder needing another file stops and reports back.
3. **Build in DAG order with codex agents** — one bounded Codex builder per unit (spec + `~/.codex/BUILDER_STANDARD.md`), never sibling builders concurrently in a dirty checkout. The builder runs VERIFY and keeps the real output. Without subagents, separate in time: spec, build, then re-read the diff.
4. **Audit each unit** with a distinct auditor against the same spec (PASS/FAIL tied to spec lines; twice-failing unit gets re-specced). Integrate with `~/.codex/tools/check-all/check_all.sh <repo>` and close per `~/.codex/skills/compact-prep/SKILL.md`.

Detail (phases, unit format, self-audit, why it works, former description): `docs/code-decompose.md` → "Codex edition notes".
