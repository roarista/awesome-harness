# code-decompose (detail)

Moved verbatim from `skills/code-decompose/SKILL.md` (U6 trim). The skill now holds only the pointer summary.


# code-decompose

> **Steps 4-6 of THE PROCEDURE** (`/awesomeharness`). Entry condition: `ml search`+understand+REUSE/ADAPT/REJECT already returned a **BUILD** gate + the residual gap. If that hasn't happened, do it first — do not re-discover here.

The whole point: **the change must be fully understood before any code is written — both the code that exists and the code we intend to write — and that understanding must be written down precisely enough that a cheap model can execute it without judgment.** Decomposition is the expensive thinking step; execution is the cheap step done at volume. If the spec is complete, a cheaper coder can be trusted — that trust is the entire reason this skill exists.

**Context hygiene is the core design constraint.** The main orchestrator must NOT read the whole codebase to do this — that floods its context with implementation detail it doesn't need and can't afford to carry across a long session. Instead, the heavy code-reading happens inside a **decomposer subagent** whose context is disposable. The orchestrator holds only the general goal and the compact specs that come back. Never skip to coding; a vague instruction makes the same wrong assumption repeatedly and confidently.

## Phase 0 — Frame the goal (orchestrator — stay light)

The orchestrator does NOT read the implementation. It writes a short brief and nothing more:
- The general intent in plain language (what should be true when done).
- Hard constraints / what not to break, and pointers to where the work likely lives (a dir, a module — not a full read).
- Then it spawns the decomposer subagent. That's it. The orchestrator's context stays clean.

## Phase 0b — FILE PLAN (orchestrator, mandatory, before any Unit)

Structure is the orchestrator's job (Ro 2026-10-03): builders lack the big picture, and "split it" yields unplanned files and functions cut midway. Before spawning the decomposer:
1. `wc -l` every file the change will touch or create (signatures via `skeleton.py`/graphify; no body reads).
2. Put this table in the brief:
```
path | one-line responsibility | public interface (signatures) | lines now -> budget after (<=200)
```
3. A touched file that would exceed 200 gets its split planned as its own first unit: a **move-only refactor** (behavior unchanged, same tests green before and after), cut only at function/module boundaries, never mid-function. Later units are `after: U1`.
4. Each unit's CHANGE names only files from the plan. A decomposer or builder that needs another file, or would break a budget, stops and reports back; the orchestrator amends the plan.

## Phase 1 — Decompose (decomposer SUBAGENT, premium model: Opus 4.8 / Fable 5)

This runs as a **subagent**, not in the main loop, so all the code-reading context stays here and never touches the orchestrator. Its prompt is the Phase-0 brief. It returns ONLY the distilled output below — not the raw code it read.

The decomposer's first action is to READ the discovery artifact (`.scratch/discovery/<slug>.md`) passed in the Phase-0 brief, and carry its REUSE/ADAPT/REJECT verdicts and gate forward verbatim. Re-run a discovery step (graphify / `skeleton.py` / `rg`) only if the artifact leaves the residual gap ambiguous. Only then does it produce:
1. **Understanding** (3-6 lines max): what exists now (with `file:line` anchors), what we want, and the gap. It MUST include the discovery **REUSE/ADAPT/REJECT** capability decisions and the **STOP/PLAN/BUILD gate** — *before* any Units. **If the gate is STOP or PLAN, the decomposer returns that (with its reasoning) instead of Units.** Compact — this is a summary, not a transcript of everything it read.
2. **Units** — the gap split into the **smallest independently-verifiable pieces**. Keep splitting until each is mechanical to execute. Each unit is a self-contained spec, because the coder will have NO prior context:

```
UNIT <n>: <one-line title>
  CONTEXT  — what exists, with file:line. Exactly the code/state the coder will touch.
  REUSE    — discovery artifact path + the exact REUSE/ADAPT decisions and source anchors;
             no invented APIs; CHANGE covers only the residual gap.
  CHANGE   — exactly what to write/modify. Precise enough that there is one correct interpretation.
  GOAL     — the outcome this unit produces and why (so the coder resolves ambiguity correctly).
  OUT-OF-SCOPE — what the coder must NOT touch or add (files, features, refactors); Claude 5 over-delivers.
  VERIFY   — the concrete check that proves this unit is done: the command to run, the test,
             the expected output, or the file state to inspect. Defined BEFORE execution.
  AFTER    — blocking edges (`after: U1, U2`); units form a DAG. Dispatch the frontier
             (units whose blockers are done). CHANGE names only FILE PLAN paths.
```

A unit without a concrete VERIFY is not ready — the decomposer must define the check or split further. The decomposer writes NO production code; it only specs.

## Phase 2 — Receive & route (orchestrator — still light)

The orchestrator gets back the compact specs (not the codebase). It sanity-checks them against the goal, surfaces the plan to Ro if the change is large or has real trade-offs, then routes each unit to a coder subagent. It carries only the specs forward — never the decomposer's raw reading.

## Phase 3 — Execute (BUILDER = the router's pick)

The builder is whatever the router picks from live usage (`python -m fmr route`; fallback `tools/route-model.sh`): a `codex` agent for Codex, a `claude` agent for Claude. Main only orchestrates and never writes the code itself. The map + reuse decision were already established by discovery in Phase 1 (graphify + repowise together); pass those anchors down to the coder — do not re-run discovery here.

Spawn one worker per independent unit (the DAG frontier in parallel; blocked units wait). Each worker prompt = the **BUILDER CODING STANDARD** (`~/.claude/BUILDER_STANDARD.md`) + that unit's full spec + "implement exactly this; run VERIFY; report the VERIFY output verbatim; do not expand scope." Paste-ready wording for that prompt: `docs/CODING_AGENT_PROMPTING.md`. Because the spec is complete, a cheaper model is sufficient — the more decomposed the spec, the cheaper the model you can trust. Respect the global spawn depth limit (2). On a worker stall, kill its process tree.

Blast radius was already computed during discovery (Phase 1, pulled early) and rides in each unit's **REUSE** field as the impacted symbols/neighbors — pass it to the coder so it doesn't grep blind. Re-run `~/.claude/tools/graphify-blast.sh <files>` (bare = use `git diff`) only if the touch-set changed since decomposition.

If a `scaffold-<category>.md` exists for this task-category (in `~/.claude/scaffolds/`), pass its verified approach to the decomposer/coder as the starting decomposition — don't re-invent it.

## Phase 4 — Audit (auditor = the other model family) — gets the SAME spec

The auditor is always the other family (cross-family): Codex-built → `opus48-audit` / `opus`; Claude-built → `codex-audit` (or the other Claude auditor if Codex is exhausted).

For each unit (or each batch), spawn an auditor with the **same CONTEXT/CHANGE/GOAL/VERIFY spec** plus the worker's diff. The auditor checks the implementation *against its spec*, not against vibes:
- Does the change match CHANGE exactly? Anything extra (scope creep) or missing?
- Does it actually achieve GOAL, including the edge cases from Phase 1?
- Bugs, inconsistencies, broken assumptions, violated conventions.
- Did VERIFY genuinely pass, or was the result assumed? (Demand the real output.)

Auditor returns: PASS / FAIL + specific findings tied to spec lines. On FAIL, the orchestrator hands the finding back to a worker (re-spec if needed). If a unit fails audit twice, the orchestrator handles it directly — don't spin a third worker.

## Phase 5 — Integrate & close (orchestrator)

1. Run the **real, deterministic verifier** for the whole change (full test suite / real-DB suite / run the app / screenshot — whatever proves the feature works in practice, not just that it compiles).
2. `ml record` — exact syntax and the <=2-sentence rule: see `compact-prep` — the durable lessons: any failure mode hit, any decision + rationale, any new convention. This is what makes the next change smarter.
   - **Scaffold capture (Ornith ledger) — now AMBIENT, don't hand-run it.** Write the winning APPROACH (the decomposition/routing that worked, not the code) to a file, then set four env vars on the step-1 `check_all.sh` run. `check_all.sh` calls `scaffold-record.py` itself, but only on a GREEN run — so the capture cannot happen without a real PASS, and a builder can never record its own scaffold:
     ```sh
     SCAFFOLD_CATEGORY=<task-category> SCAFFOLD_APPROACH=.scratch/approach.md \
     SCAFFOLD_ITERS=<iterations_it_took_to_pass> SCAFFOLD_AUDITOR=<auditor model> \
       ~/.claude/tools/check-all/check_all.sh <repo>
     ```
     It only keeps the scaffold if it beat the prior one (fewer iterations) — promote-on-beat. Recall re-injects it next time. If you skip the env vars, nothing is recorded (that is the only failure mode; there is no manual fallback command).
3. Close per the `compact-prep` skill (THE PROCEDURE step 7) — commit → record → update state → push.


See `~/.claude/projects/-Users-rodrigoarista/memory/global_orchestration_rules.md` for model routing, the loop framework, and the mechanical-gate principle.


## Codex edition notes

Moved verbatim from `codex/skills/code-decompose/SKILL.md` (U10 trim). The Codex skill now holds only the pointer summary.


# code-decompose (Codex edition)

> **Steps 4-6 of THE PROCEDURE** (`~/.codex/AGENTS.md`). Entry condition: `codebase-first` already returned a **BUILD** gate plus the residual gap. If it hasn't run, run it first — do not re-discover here.

The point: **the change must be fully understood before any code is written — the code that exists and the code you intend to write — and that understanding must be written down precisely enough that it could be executed without further judgment.** Decomposition is the expensive thinking step; execution is the cheap step done at volume.

Use one bounded Codex builder per unit and a distinct auditor against the same spec when native subagents are available. Never run sibling builders concurrently in a dirty checkout. If subagents are unavailable, preserve the separation *in time*: finish specing, build, then re-read the diff against the spec with independent-auditor eyes.

## Phase 0 — FILE PLAN (mandatory, before any Unit)

Structure is the orchestrator's job (Ro 2026-10-03): builders lack the big picture, and "split it" yields unplanned files and functions cut midway. Before specing units:
1. `wc -l` every file the change will touch or create (signatures via `tools/skeleton.py`/graphify; no body reads).
2. Write the table:
```
path | one-line responsibility | public interface (signatures) | lines now -> budget after (<=200)
```
3. A touched file that would exceed 200 gets its split planned as its own first unit: a **move-only refactor** (behavior unchanged, same tests green before and after), cut only at function/module boundaries, never mid-function. Later units are `after: U1`.
4. Each unit's CHANGE names only files from the plan. A builder that needs another file, or would break a budget, stops and reports back; amend the plan first.

## Phase 1 — Decompose (write the specs first, no code)

Start from the `codebase-first` discovery artifact (`.scratch/discovery/<slug>.md` if present) and carry its REUSE/ADAPT/REJECT verdicts and gate forward verbatim. Then produce:

1. **Understanding** (3-6 lines): what exists now with `file:line` anchors, what we want, and the gap. Include the REUSE/ADAPT/REJECT decisions and the STOP/PLAN/BUILD gate. **If the gate is STOP or PLAN, output that with its reasoning instead of Units and hand back to Ro.**
2. **Units** — the gap split into the smallest independently-verifiable pieces. Keep splitting until each is mechanical. Each unit is self-contained:

```
UNIT <n>: <one-line title>
  CONTEXT  — what exists, with file:line. Exactly the code/state you will touch.
  REUSE    — the exact REUSE/ADAPT decisions + source anchors; no invented APIs;
             CHANGE covers only the residual gap.
  CHANGE   — exactly what to write/modify. One correct interpretation only.
  GOAL     — the outcome this unit produces and why.
  VERIFY   — the concrete check that proves this unit is done: the command, the test,
             the expected output, or the file state. Defined BEFORE execution.
  AFTER    — blocking edges (`after: U1, U2`); units form a DAG (your execution order).
             CHANGE names only FILE PLAN paths.
```

A unit without a concrete VERIFY is not ready — define the check or split further. Write NO production code in this phase.

If the change is large or has real trade-offs, surface the unit list to Ro before executing.

## Phase 2 — Build, one unit at a time, in AFTER (DAG) order

For each unit, in order:

1. Re-read the unit spec and give it, plus `~/.codex/BUILDER_STANDARD.md`, to one bounded builder. If delegation is unavailable, execute it yourself.
2. Write the **minimum** code that satisfies CHANGE. Nothing extra — scope creep is a spec violation, not a bonus.
3. Run that unit's VERIFY and keep the real output. Never report a VERIFY you did not run.

Do not start unit N+1 until unit N passes its own VERIFY.

## Phase 3 — Self-audit each unit against its own spec

Immediately after each unit's VERIFY, give the same spec and resulting diff to a distinct auditor. If delegation is unavailable, switch roles and read `git diff` for that unit **against the written spec**, not against your memory of what you meant.

- Does the diff match CHANGE exactly? Anything extra or missing?
- Does it actually achieve GOAL, including the edge cases from Phase 1?
- Bugs, broken assumptions, violated repo conventions?
- Did VERIFY genuinely pass, with real output?

Record PASS / FAIL + findings tied to spec lines. On FAIL, fix and re-verify. If the same unit fails twice, stop and re-spec it — a unit that resists twice is under-decomposed.

The audit is only worth something if you read the diff fresh. Reasoning from what you intended to write is the failure mode this phase exists to catch.

## Phase 4 — Integrate and close

1. Run the **real, deterministic verifier** for the whole change (full test suite, run the app, the repo's gate commands — whatever proves the feature works in practice, not just that it compiles). `~/.codex/tools/check-all/check_all.sh <repo>` gives you the universal battery.
2. Close per `~/.codex/skills/compact-prep/SKILL.md` (THE PROCEDURE step 7): commit → record → `.now.md` + STATE → push.

## Why this beats one big prompt

- The written spec makes "done" objective and checkable, instead of a feeling.
- Auditing against a spec you wrote *before* the code catches inconsistencies that re-reading with intent in mind cannot.
- Small units mean a failure is localized to one unit's diff, not to the whole change.

## Former description (moved from frontmatter, context diet U8)

'The standard coding workflow for a Codex session — decompose a code change into small, independently-verifiable units BEFORE writing any of it, then execute and self-audit them one at a time. Use whenever you are about to write or change code beyond a one-line edit: features, refactors, bug fixes, new modules, pipeline stages. Activates on "build", "implement", "add this feature", "refactor", "write the code for", "change X to do Y". Skip only for truly trivial single-line edits.'
