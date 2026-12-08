# Scope to atoms

Runs after Ponytail (REUSE/ADAPT/REJECT) and before any unit spec, for
non-trivial work. Output: a filled `.planning/units/SCOPE-TEMPLATE.md`.
Its leaves become `.planning/units/TEMPLATE.md` units. Goal: no code is
written for a step nobody can explain in plain words.

Rule of evidence: every claim carries a source — `file:line`, a command
and its output, or `Ro said <date>`. Anything not sourced is tagged
`[inferred]`. An `[inferred]` claim that a leaf depends on is an open
question until it is checked.

## 1. Scope (go broad first)

Inventory before deciding anything. One line per item, each sourced.

- **Goal**: the end state in Ro's words, plus what is explicitly out.
- **Constraints**: budgets (200-line files, 2500-byte skills), rules from
  CLAUDE.md/AGENTS.md, "no new deps", "no new hooks", deadlines.
- **Files**: found with graphify (structure) and `rg` (text), not memory.
  List each file that is read, changed, or consumes the change.
- **Actors/consumers**: who runs or reads it (Ro, orchestrator, builder,
  auditor, hooks, CI, cloud sessions, mirrors such as `codex/`).
- **Sources**: docs, transcripts, prior units, audits that inform it.

Stop scoping when a new search turns up nothing new. Missing a consumer
here is the usual cause of a rejected audit later.

## 2. Decompose (abstract -> atoms)

Write a tree. Top level: 2-6 abstract steps that together reach the
goal. Split each step into sub-steps, and keep splitting.

An **atom** is a leaf you can explain in <=3 plain sentences that name:
its inputs, its output, and the exact files it touches.

Stop rule — stop splitting a node when either holds:
- it is an atom (explainable as above), or
- splitting it further would only name lines inside one file.

If a leaf cannot be explained in plain words, do not split it blindly
and do not code it: it goes to OPEN-QUESTIONS.

## 3. Unknowns (OPEN-QUESTIONS)

One numbered list. Each item is exactly one of:
- **research**: a command or read that will answer it (`rg`, graphify,
  a test run, a doc). Do it, record the answer with its source.
- **ask Ro**: a decision only Ro can make. Ask; record `Ro said <date>`.

Each item names the leaf it blocks. A leaf with an open item gets no
unit spec. Closed items stay in the list with their answer, so the
reasoning survives compaction.

Ask Ro in one batch (AskUserQuestion, <=4 questions, options with a
recommended default) before specs; research-only unknowns go to
parallel read-only subagents.

## 4. Exit

- Every leaf is an atom and has no open question.
- Each atom (or a small group of atoms that share one file and one
  VERIFY) becomes one TEMPLATE unit: CONTEXT from the sources, CHANGE
  from the atom sentence, VERIFY from its stated output.
- The UNITS section maps unit ID -> atoms, and records DAG edges
  (which unit must land first). FILE PLAN then follows
  `skills/code-decompose/SKILL.md` / `docs/code-decompose.md`.

Trivial work (one file, one obvious edit, nothing unknown) skips this
and goes straight to a unit spec.

## Worked example: the cloud-dispatch nudge (U11)

Sources: `.planning/units/U11-router-dispatch.md` (spec, cited `U11:n`),
`tools/route-model.sh`, `tools/dispatch-cloud.sh`,
`tests/test_route_dispatch.sh`.

Scope:
- Goal: every build routing answer tells the agent to dispatch to the
  cloud (`U11:6`).
- Evidence: prose rule `~/.claude/CLAUDE.md:11` was ignored; 11 local
  builders, 0 `dispatch-cloud.sh` calls on 2026-12-01 (`U11:2`).
- Constraint: no new hooks (Ro 2026-12-01, quoted at `U11:2`); only
  `tools/route-model.sh` + one new test, net growth <=15 lines (`U11:4`).
- Files: `tools/route-model.sh` changed; `tests/test_route_dispatch.sh`
  new (`U11:4`); `tools/dispatch-cloud.sh` is only the named target,
  not edited (`tools/route-model.sh:39`, `tools/dispatch-cloud.sh:1-5`).
- Consumers: the agent reading router output; router output is followed
  more than prose (mulch note, `U11:2`). Repos without a GitHub origin
  [inferred] (they became case B2).

Tree:
- A. Know when a task is a build
  - A1 atom: the `is_judgment` regex classifies audit/review words; it is
    computed before the fmr branch so both paths see it
    (`tools/route-model.sh:33-34`, fmr branch starts at `:43`).
- B. Tell the agent where to build
  - B1 atom: an EXIT trap prints one `DISPATCH:` line when `launched=1`
    and `is_judgment=0`; `launched` is set on the fmr build path and the
    legacy LAUNCH (`tools/route-model.sh:35-42`, `:57`, `:93`).
  - B2 atom (after Q1): origin contains `github.com` -> `DISPATCH: cloud
    -> ~/.claude/tools/dispatch-cloud.sh <spec>`, else `DISPATCH: local
    (no GitHub origin)` (`tools/route-model.sh:38-40`).
- C. Prove it
  - C1 atom: temp repos (one with a github.com origin, one without), four
    cases: cloud, local, audit -> no line, do-not-launch -> no line
    (`tests/test_route_dispatch.sh:10-12`, `:24-29`).

OPEN-QUESTIONS:
- Q1 (blocks B2, research, closed): what if the caller repo has no GitHub
  origin? `dispatch-cloud.sh` refuses without a pushed upstream branch
  (`tools/dispatch-cloud.sh:39-46`); that it needs GitHub specifically is
  [inferred]. Answer: fall back to a local line (`U11:4`), implemented
  at `tools/route-model.sh:40`.

UNITS: U11 = A1 + B1 + B2 + C1: one file + its test, one VERIFY
(`U11:4`, `U11:8-12`).
