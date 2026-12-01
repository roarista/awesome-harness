# Research: Matt Pocock's structure/boundary workflow (github.com/mattpocock/skills)

Date: 2026-10-03. Source: live fetch of `mattpocock/skills` repo (raw SKILL.md files), aihero.dev, secondary write-ups.

## What Pocock actually does

Repo: https://github.com/mattpocock/skills (`.claude`-style skill pack, MIT). Relevant skills live under `skills/engineering/`: `codebase-design`, `improve-codebase-architecture`, `domain-modeling`, `to-spec`, `to-tickets`, `implement-spec`, `implement`, `tdd`.

**1. Boundaries are decided by a human-in-the-loop design conversation, not by one orchestrator writing a file tree up front.**
`to-spec` (spec from conversation) → `to-tickets` (spec/plan → tracer-bullet tickets) are both `disable-model-invocation: true`, i.e. explicitly human-triggered checkpoints. Quotes:
- `to-spec`: "Sketch out the seams at which you're going to test the feature... Check with the user that these seams match their expectations." Implementation Decisions section of the spec explicitly includes "The modules that will be built/modified, The interfaces of those modules" — but "Do NOT include specific file paths or code snippets. They may end up being outdated very quickly."
- `to-tickets`: "Break the work into tracer bullet tickets... Give each ticket its blocking edges... Present the proposed breakdown as a numbered list... Ask the user: Does the granularity feel right?... Iterate until the user approves the breakdown." Tickets avoid file paths/snippets for the same staleness reason.

So Pocock plans at the **module/interface/seam** level and the **ticket (vertical slice)** level, explicitly *not* at the file-path level. A named human (or orchestrator acting for the human) approves seams and ticket boundaries before any builder runs — that part matches Ro's instinct — but the artifact is prose decisions + a task graph, not a file/folder listing.

**2. Each unit of work = one tracer-bullet ticket, sized for a cold context window.**
`to-tickets`: "Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer... Each slice is sized to fit in a single fresh context window... each ticket reads like something a fresh session could finish without you in the room." Tickets declare **blocking edges** (a DAG), not file lists — "the frontier" (tickets whose blockers are done) is what's dispatched next, enabling concurrent implementer subagents in `implement-spec`.

**3. Deep-module discipline is enforced as *review*, not as upfront file-size caps.**
`codebase-design` (the vocabulary skill): "The best modules are deep: a lot of behaviour behind a small interface, placed at a clean seam, testable through that interface." It gives a concrete test — **the deletion test**: "Imagine deleting the module. If complexity vanishes, it was a pass-through [shallow, bad]. If complexity reappears across N callers, it was earning its keep [deep, good]." And: "One adapter means a hypothetical seam. Two adapters means a real one" (don't split a module into its own seam speculatively).

`improve-codebase-architecture` is the standing architecture-review mechanism: it scans the codebase (weighted toward recent git-log hot spots), applies the deletion test to anything shallow, and produces an HTML report of "deepening opportunities" (files/modules involved, problem, solution, before/after diagram, strength rating) for a human to pick from — this runs **after** code exists, as an ongoing audit, not as a pre-dispatch gate.

**4. `implement-spec` is the closest thing to an orchestrator that keeps builders scoped.**
It runs implementer subagents per ticket, each in its own git worktree/branch, communicating "primarily through context pointers: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers." Each implementer "calls the Skill tool with `tdd`" (red-green-refactor at pre-agreed seams) to build its ticket, then merges to an integration branch; a merger subagent integrates; code-review runs once at the end on the integration branch.

**5. No explicit ≤200-line-file rule, no file/folder plan artifact.** Nothing in the fetched skills enforces a per-file line budget or a from-scratch file/folder manifest. The boundary unit he enforces is the **module/interface/seam** and the **ticket**, deliberately file-path-agnostic because "file paths... end up being outdated very quickly." Where a file literally ends up, and how big it is, is left to TDD + the deep-module review loop (`codebase-design`'s "can I reduce the number of methods / simplify params / hide more complexity" questions), applied by whichever agent (human or sub-agent) is implementing, then audited later by `improve-codebase-architecture`.

## Does this support Ro's view?

Partially, with a real difference in *what* gets planned up front.

**Supports:**
- Agrees that builders should not improvise module boundaries alone — a planning step (to-spec/to-tickets) happens before any implementer subagent is dispatched, and a human approves it. This matches "sub-agents lack the big picture, so structure is decided before dispatch."
- Agrees builders should get narrow, pre-scoped units (tracer-bullet tickets sized to a single fresh context) rather than open-ended "build the feature" — same spirit as Ro's per-unit dispatch via `code-decompose`.
- Agrees on an explicit interface-first discipline (deep modules, seams) that an orchestrator-level skill (`codebase-design`) enforces vocabulary-wise across all other skills.

**Differs:**
- Pocock plans at the **interface/seam/module level in prose**, not a literal file/folder tree with line-count budgets. He explicitly avoids baking file paths into specs/tickets because they go stale — the opposite instinct from "plan file structure first."
- His size constraint is "fits in a fresh context window" (a ticket-sized unit of *behavior*), not "≤200 lines per file." There's no mechanism that stops a builder from writing a 600-line file as long as the module stays deep/testable — that's caught later by `improve-codebase-architecture`'s audit pass, not prevented up front.
- Architecture correction is largely **after-the-fact and human-triggered** (`improve-codebase-architecture` is `disable-model-invocation: true`, run periodically against git-log hot spots), not a gate the orchestrator runs before every dispatch.
- He never cuts a function "midway" either, but that's a TDD/implementer-level discipline (`implement`: "Use /tdd where possible, at pre-agreed seams"), not something the orchestrator pre-plans by naming functions — the seam (test boundary) is decided jointly, the function bodies are implementation detail left to the builder.

## 3 concrete mechanisms worth copying into the harness

1. **A human/orchestrator-approved planning artifact before any builder runs** — adopt `to-spec`'s "Implementation Decisions: modules to be built/modified + their interfaces" and `to-tickets`'s "present the breakdown as a numbered list, quiz the user, iterate until approved" pattern. Concretely: before dispatching `code-decompose` units, the orchestrator should produce and get explicit approval on a short module/interface list (what each module's public surface is) — this is the piece closest to Ro's "file structure planned before dispatch," just keyed on modules/interfaces rather than literal paths. We can still additionally pin a file path + line budget per module, since nothing in Pocock's approach forbids that — he just doesn't do it (staleness concern), which we can mitigate by having the orchestrator (not the builder) own and update the path.

2. **Ticket = tracer-bullet unit sized to a fresh context, with explicit blocking edges (a DAG), not a flat list.** Worth copying directly: each dispatched unit should declare what it's blocked by, so the orchestrator can compute "the frontier" and dispatch independent units concurrently instead of serially. This is more rigorous than our current one-unit-at-a-time framing.

3. **A standing architecture-review skill that runs the deletion test on recent hot spots and reports deepening candidates with a before/after.** Even if we keep our ≤200-line / no-mid-function-cut rule as a pre-dispatch gate (stricter than Pocock), we should add his post-hoc check: periodically scan git-log hot spots, apply "would deleting this module concentrate or just relocate complexity," and surface shallow-module/oversized-file candidates for human review — catches drift that a pre-dispatch-only gate misses once files evolve over multiple units.

## Sources

- https://github.com/mattpocock/skills (raw SKILL.md: `skills/engineering/codebase-design/SKILL.md`, `.../improve-codebase-architecture/SKILL.md`, `.../to-spec/SKILL.md`, `.../to-tickets/SKILL.md`, `.../implement/SKILL.md`, `.../implement-spec/SKILL.md`, `.../domain-modeling/SKILL.md`)
- https://www.aihero.dev/skills-to-issues
- https://x.com/mattpocockuk/status/2014328793746251841 ("tracer bullet" magic word)
- Secondary coverage (used only for discovery, not quoted as primary): https://tosea.ai/blog/matt-pocock-skills-claude-code-guide , https://www.developersdigest.tech/blog/github-trending-skills-2026-05-13 , https://geekbye.com/blog/mattpocock-skills-claude-code , https://www.vibesparking.com/en/blog/ai/2026-04-07-mattpocock-skills-analysis/
