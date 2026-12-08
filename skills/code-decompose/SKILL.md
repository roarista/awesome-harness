---
name: code-decompose
description: "Decompose a code change into CONTEXT/CHANGE/GOAL/VERIFY units for builder subagents. Use before any build, refactor or fix beyond one line."
---

# code-decompose

Steps 4-6 of THE PROCEDURE. Entry: discovery already returned a BUILD gate + the residual gap. Non-trivial work also requires a finished scope doc (`.planning/units/SCOPE-TEMPLATE.md` per `docs/scope-to-atoms.md`, no open questions on the leaves being specced).

1. **Write the spec from `.planning/units/TEMPLATE.md`** — one file per unit under `.planning/units/`: CONTEXT (file:line), REUSE, CHANGE, OUT-OF-SCOPE, GOAL, VERIFY (concrete commands, defined before execution), after-edges. A unit without a concrete VERIFY is not ready.
2. **FILE PLAN is owned by the orchestrator** — before any unit: `wc -l` each touched/created file, table `path | responsibility | public interface | lines now -> budget (<=200)`. Over-budget files get a move-only split unit first. CHANGE names only FILE PLAN paths; a builder needing another file stops with PLAN_CHANGE_REQUIRED.
3. **Dispatch with `tools/dispatch-cloud.sh`** — one builder per DAG-frontier unit; the builder runs VERIFY and pastes the real output. Audit cross-family against the same spec; integrate and close per `compact-prep`.

Detail (decomposer subagent phases, routing, audit, scaffold capture): `docs/code-decompose.md`.
