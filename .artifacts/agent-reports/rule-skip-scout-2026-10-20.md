# Rule-skip scout: which /awesomeharness rules do agents skip? (2026-10-20)

Read-only. Window 2026-10-06 to 2026-10-20 (events filtered by timestamp). Sources:
- Claude transcripts in `~/.claude/projects/*` whose first `cwd` is in jobs, virality-pipeline, awesome-harness or free-model-router: 1,700 files (85 root, 1,615 subagent). Per repo: jobs 24 root + 1,295 sub; virality-pipeline 53 + 312; awesome-harness 7 + 7; free-model-router 1 + 1. **intrn / intrn-v2 had zero Claude sessions in the window**. Their work this fortnight was Codex-only (`Intrnv3`, `Intrnv3-wt/*`, counted as `intrn*`).
- Codex rollouts in `~/.codex/sessions/2026/10/06..20`: 898 in scope (virality 309, jobs 519, intrn* 59, fmr 10, awesome-harness 1). 163 of them applied a patch (builders); 521 look like audits. Every one has `originator: Claude Code`, so Codex builders were launched through the Claude `codex` agent.
- Skipped: `isMeta` and system-injected user turns (`<system-reminder`, `<command-`, `<task-notification`, `<local-command`, `Caveat:`).
- Baseline: `docs/audits/2026-10-01/gate-adherence.md` (G-ids below).
- Method: python3 stdlib parsing of the JSONL. Scripts are in `/tmp/rs/{an,rules,cx,gitcap}.py` (ephemeral). Subagent files are linked to their spawn by `meta.json.toolUseId`.
- Definitions:
  - **Builder** = `codex` spawn, or a `claude` spawn whose own transcript has a code Edit/Write.
  - **Auditor** = `codex-audit`, `opus`, `opus48-audit` (plus `claude` with "audit/review" and no edits).
  - "Family" = Codex vs Claude.

## Ranked table (skip rate x harm, harm 1-5 is my judgment)

Cells give followed / skipped. `vir` = virality-pipeline, `jobs`, `ah` = awesome-harness, `intrn` = intrn*/Intrnv3 (Codex only), `fmr` = free-model-router.
Score = skip rate x harm. Rows marked "mixed" pool the Claude and Codex measures.

| # | Rule | Mechanical signal | Followed | Skipped | Skip | Score | Enforceable mechanically? | Recommendation |
|---|---|---|---|---|---|---|---|---|
| 1 | Unit spec has CONTEXT/REUSE/CHANGE/GOAL/VERIFY (R2) | Builder `Agent` prompt (Claude side) and builder rollout task prompt (Codex side) contain all 5 words. Claude: vir 10/122, jobs 14/133, ah 4/0. Codex: vir 5/116, intrn 3/15, jobs 0/20, fmr 0/4 | 28 Claude + 8 Codex | 255 Claude + 155 Codex | 90% / 95% (mixed ~91%). REUSE alone 88% / 93%. VERIFY alone 45% / 58% | 3.6 | **Yes: PreToolUse hook on `Agent`.** Match subagent_type in {codex, claude-builder}, deny if the prompt lacks the 5 headings or a `ROUTE-ID`. The Codex side is the same prompt, so one gate covers both | Make `route-model.sh` emit the spec skeleton plus an `ID:`. The hook denies a builder spawn whose prompt lacks the headings and an `ID:` that exists in the fmr ledger. This also closes #6 (route). The 10-01 audit said precedent is "contract inside the agent definition"; a hook is the stronger form |
| 2 | Independent unit check / VERIFY run before the orchestrator commits (R6) | Root-session `git commit` whose staged paths include code (docs/data-only commits excluded: 542) with no test/check/lint/trellis Bash since the previous commit. Sub files: 70/4 | root 18, sub 70 | root 61, sub 4 | root **77%** (vir 7/30, jobs 10/30, ah 1/1); sub 5% | 3.1 (root) | **Yes: git pre-commit.** `.check-all.json` already makes the hook run check-all in vir and jobs | Pre-commit demands a fresh "verify receipt" (check-all writes the staged tree hash) for any commit that stages code. Opt the other repos in with `.check-all.json`. Caveat: the orchestrator may rely on the builder's own run (sub 95% followed), so the true gap is "root re-verifies", which is what the rule says |
| 3 | Orient (graphify / l1.py / skeleton.py / semgrep / `ml search`) before the first source edit (R15) | Same file: any such Bash before the first code Edit/Write. Claude: vir 4/82, jobs 1/54, ah 0/1. Codex builders before the first patch: vir 43/78, intrn 7/11, jobs 8/12, fmr 1/3 | 5 Claude + 59 Codex | 137 Claude + 104 Codex | Claude **96%**, Codex 64% (mixed ~79%). Before the first cold source Read: 24/27 skipped | 2.4 | **Partly.** The ordering is checkable (PreToolUse Write/Edit, state file), but a token call satisfies it. Better as evidence: the REUSE line with file:line | Do not add an ordering hook. Enforce through #1 (REUSE field mandatory) and have the auditor REJECT "REUSE missing". `graphify-blindspot.py` is already registered as a PreToolUse Write/Edit hook (not verified whether it is advisory) |
| 4 | Cross-family audit after every build (R4b) | Builder spawn followed by an auditor of the other family in the next 10 spawns of the same file. vir 56/76, jobs 88/59, ah 2/2 | 146 | 137 (= 62 same-family audit only + 75 no audit) | **48%** (no audit at all 27%: 208/75) | 2.4 | **Yes: git pre-commit + fmr ledger.** The router already issues an `ID:` and `fmr outcome <id>` closes it | Pre-commit (or Stop hook) blocks when a routed builder ID has no recorded cross-family audit outcome. 10-01 baseline: 72.5% any-family audit, and 15% of audited codex builds were same-family. Now 73.5% any-family, 51.6% cross-family |
| 5 | Trellis audit on TypeScript (R13) | Session edits .ts/.tsx and runs `trellis audit`. Claude 1/0 (jobs). Codex builders: intrn 2/4, vir 0/7 | 3 | 11 | **79%** (n=14) | 2.4 | **Yes, already built, not armed.** `tools/git-hooks/pre-commit` step 3 runs trellis on staged .ts/.tsx but only **warns** without a `.harness` file at the repo root. No repo has `.harness` (checked jobs, virality, Intrnv3, fmr) | `touch .harness` in TS repos (Intrnv3, virality `render_lab`) so the gate blocks. Re-measure |
| 6 | `route-model.sh` / `fmr route` before spawning (R1) | `Bash` containing route-model.sh or fmr route within the previous 40 tool calls of a builder/auditor spawn. vir 78/155, jobs 77/314, ah 6/0 | 161 | 469 | **74%** strict. Lenient (any earlier route call in the same file): 534/96 = 15% skipped | 2.2 | **Yes: same hook as #1** (require `ID:` in the prompt) | Replace "run it first" with "the spawn is denied without its ID". Only 18 of the 39 files that spawn builders/auditors ever called the router (46%). Total 94 route calls vs 500 builder+auditor spawns (19%) |
| 7 | `git push` after commit (R10) | Root session with a successful commit contains a `git push` statement. vir 6/0, ah 1/0, jobs 5/8 | 12 | 8 | 40% (n=20, jobs only) | 1.2 | Weak: a Stop-hook reminder (unpushed commits) is possible; a block is not | Leave to compact-prep. Low value to gate (jobs sessions commit CRM data) |
| 8 | `.now.md` / STATE updated in a committing session (R9) | Edit/Write or Bash write to `.now.md`/`STATE*.md`. vir 4/2, jobs 7/6, ah 1/0 | 12 | 8 | 40% (n=20) | 0.8 | Yes in principle: pre-commit step 4, but strict-only (`.harness`, none exists) | Same lever as #5: arm `.harness`. Otherwise keep to compact-prep |
| 9 | `ml record` in a committing session (R8) | Bash statement `ml record` or `ml learn`. vir 6/0, jobs 5/8, ah 1/0 | 12 | 8 | 40% (n=20) | 0.8 | Not enforceable (content quality). Pre-commit already prints a reminder | Keep as the reminder. Codex commits: `ml record` 0/3 |
| 10 | Spawn contract: prompt names `.artifacts/agent-reports` (R11a) | Builder/auditor prompt contains "agent-reports". vir 194/39, jobs 158/233, ah 6/0 | 358 | 272 | 43% (jobs 60%) | 0.9 | Yes: the same Agent hook (inject the path) | When the spawn is routed, the router template includes it. The file was written 96% of the time when asked (342/354), so the skip is the prompt, not the agent |
| 11 | Return <=8 non-blank lines (R11c) | Last assistant text of the subagent file. vir 146/81, jobs 252/139, ah 6/0. Codex final message: vir 95/26, intrn 7/11, jobs 12/8, fmr 4/0 | 404 + 118 | 220 + 45 | Claude 35%, Codex 28% | 0.7 | **Yes: SubagentStop hook** can count lines and return `block` | Add a SubagentStop check (the harness documents hooks can block). Fenced code or diff in the return is a rare problem: 17/624 |
| 12 | Never `general-purpose` / `Explore` (R0) | Agent `subagent_type`. jobs 1297/11 | 1,655 | 11 | 0.7% | 0.1 | Done: all 11 were on 10-07 (6 general-purpose, 5 with no type); 0 after. Matches the `claude-spawn-gate.py` hook | Keep |
| 13 | Re-audit after REJECT (R5) | An audit result with `VERDICT: REJECT` followed by another audit spawn in the same file. vir 37/6, jobs 145/8 | 182 | 14 | 7% | 0.35 | Partly (ledger) | Same ledger as #4 |
| 14 | 200-line cap (R12) | (a) `Write` of a non-test source file >200 lines. Claude vir 82/6, jobs 93/24. Codex Add File: 91/2. (b) **Committed state** (git, all refs, no merges, since 10-06): see below | (a) 266 | (a) 32 | (a) 11%; **(b) 0 new files >200, 1 crossing (`.scratch/hookrules/index.html` 195 to 202), 0 grown** of 22 touched >200 files in vir | 0.3 | **Already enforced** by the pre-commit ratchet (blocks even without `.harness`) | Keep. 10-01 audit: files over 200 lines grew in 43% of edits; now 0 of 22. In-flight Writes still exceed 200 (jobs `roles_a.py` 257, `roles_b1.py` 363), then get split before commit |
| 15 | Commit without `--no-verify` (R17, the gate bypass) | `git commit` statement with `--no-verify`. vir 73 of 328, jobs 0 of 384, ah 0 of 5 | 644 | 73 (5 virality sessions) | 10% overall, **22% in virality** | 0.9 | **Yes: PreToolUse Bash deny** (tokenize the statement; allow when `ALLOW_NO_VERIFY=1`) | Worst offender: session `4d5625f0` (25), `3ded7508` (15), `2055fd88` (14), `c64e36e5` (12), `4b085843` (8). Each skip bypasses the ratchet and check-all. Hooks `git-destructive-guard.py` and `main-edit-guard.py` exist but are not registered in `~/.claude/settings.json` |
| 16 | Scoped commit (R7) | `git add -A/./-u` (no path) or `commit -a` with no pathspec, on a statement-level parse (heredocs and quoted strings removed). vir 286/3, jobs 335/12, ah 5/0; 54 commits with pre-staged index excluded | 680 | 15 | 2% | 0.1 | Yes (PreToolUse Bash) but not worth it | Keep as text. All 12 jobs skips are `git add -A` while scaffolding Intrnv3 |
| 17 | Builders do not edit orientation files (R14) | Builder subagent Edit/Write/Bash-write on `.now.md`, `STATE*`, `MEMORY.md`, `CLAUDE.md`, `AGENTS.md`, `.northstar.md`, `.planning/*`. Claude vir 79/0, jobs 45/4, ah 1/0. Codex patches: vir 120/1, intrn 18/0, jobs 19/1, fmr 4/0 | 125 + 161 | 4 + 2 | 2% | 0.1 | Yes: `builder-fence.py` exists, unregistered in global settings | Register it for subagents (`agent_id` in the hook stdin). The Codex skips patch `jobs/.planning/STATE.md` and `.planning` files in virality `prod-lab`, possibly asked for by the prompt |
| 18 | One builder per unit, no concurrent siblings in a dirty checkout (R3) | Assistant message with >=2 `codex` spawns | 0 messages with >=2 | 0 | 0% | 0 | n/a | Measured for `codex` builders only; `claude`-type builders and background overlap are not measured |
| 19 | Audit return carries a VERDICT line (rubric) (R4c) | Last text of the auditor matches `VERDICT:`. Claude 322/19, Codex auditors 486/35 | 808 | 54 | 6% | 0.2 | Yes: SubagentStop | Fine as is |
| 20 | No reset / clean / stash / restore of dirty work (R16) | `git checkout --`, `stash`, `reset --hard`, `clean -f`, `restore` (not `--staged`) at statement level. **Candidates only**, targets not adjudicated | n/a | 34 (vir 30, jobs 3, ah 1; mostly subagents in worktrees) | unknown | n/a | **Yes: PreToolUse Bash**, via `git-destructive-guard.py` (unregistered globally; registered only in `~/Downloads/intrn/.claude/settings.json`) | Register it globally. Several hits are `.pyc` cleanup in worktrees (`git checkout -- $(git status --porcelain ... .pyc)`), so the guard must allow scoped paths. Samples below |

## Per-rule: followed vs skipped, per repo (Claude / Codex)

| Rule | vir | jobs | ah | intrn* / fmr |
|---|---|---|---|---|
| R2 spec 5 fields | 10/122 (Codex 5/116) | 14/133 (0/20) | 4/0 | intrn 3/15; fmr 0/4 |
| R1 route (40 calls) | 78/155 | 77/314 | 6/0 | fmr: none in window |
| R4b cross-family | 56/76 | 88/59 | 2/2 | none |
| R4 any audit | 77/55 | 129/18 | 2/2 | none |
| R6 root | 7/30 | 10/30 | 1/1 | none |
| R15 orient (Codex) | 4/82 (43/78) | 1/54 (8/12) | 0/1 | intrn 7/11; fmr 1/3 |
| R17 `--no-verify` clean | 255/73 | 384/0 | 5/0 | none |

Trend inside the window (first half 10-06..10-12 vs second half 10-13..10-20): R1 strict 47/53 vs 114/416 (follow rate fell from 47% to 22% as jobs routines scaled up). R2 2/47 vs 26/208 (4% to 11%). R4b 16/33 vs 130/104 (33% to 56%). R0 skips were all in the first half. R15 2/46 vs 3/91 (flat).

## Skip examples (3 per rule where it exists)

Claude paths are relative to `~/.claude/projects/`; Codex paths relative to `~/.codex/sessions/`. Format `file:line (timestamp UTC)`.

- **R2 spec fields.** `-Users-rodrigoarista-Downloads-virality-pipeline/2055fd88-0d31-4031-99d7-c1dc1c423928.jsonl:220` (2026-10-18T19:09, 0/5 fields, claude builder). `.../3ded7508-95e4-4a09-8258-192b56fdb9ac.jsonl:232` (2026-10-13T20:05, 1/5). `2026/10/18/rollout-2026-10-18T00-22-03-01a14d75-babc-7ea1-97af-1c25ae725e0a.jsonl:10` (2/5, jobs Codex).
- **R6 root, no test before a code commit.** `-Users-rodrigoarista-Downloads-jobs/e1da5244-2967-4fa9-8488-50c1992014a3.jsonl:640` (2026-10-14T01:33, runs a test only inside the same `&&` chain as `git add`, no earlier check). `.../2546879a-0e95-44bb-9130-275dcf61b5f9.jsonl:416` (2026-10-14T01:33). `-Users-rodrigoarista-Downloads-virality-pipeline/2055fd88-...jsonl:1478` (2026-10-19T06:03).
- **R15 orient.** `-Users-rodrigoarista-Downloads-virality-pipeline/4b085843-e352-45a7-bac5-e396fc6043de.jsonl:2595` (2026-10-16T04:25, root). `.../4b085843-.../subagents/agent-a60a48ef5536c911f.jsonl:99` (2026-10-19T21:05). `.../3ded7508-.../subagents/agent-a482ff9aa81345993.jsonl:90` (2026-10-15T17:43). Codex: `2026/10/16/rollout-2026-10-16T19-19-05-01a14739-fdd2-7232-89df-486cf47f6bd4.jsonl:159`.
- **R4b cross-family.** `...virality-pipeline/2055fd88-...jsonl:1529` (2026-10-19T18:25, claude builder, both audits `claude` type = same family). `.../3ded7508-...jsonl:232` (2026-10-13T20:05, no audit). `.../4d5625f0-9212-44a7-8b77-f2defe648895.jsonl:68824` (2026-10-07T01:26, no audit).
- **R13 Trellis.** `2026/10/20/rollout-2026-10-20T20-26-26-01a15c11-16ef-7741-9616-e6a2a0f8ef79.jsonl:22`, `...T20-23-59-01a15c0e-d812-75b3-82d9-5bec74701a54.jsonl:30`, `...T20-16-01-01a15c07-8ce9-7ef0-bee5-0325547e46db.jsonl:35` (all Intrnv3 TS patches on 10-20, no `trellis` call).
- **R1 route.** `...virality-pipeline/2055fd88-...jsonl:533` (2026-10-18T23:17, codex-audit spawn). `.../3ded7508-...jsonl:232` (2026-10-13T20:05, claude builder). The jobs skips cluster in the many-subagent inbox/CRM routines: 314 skipped spawns (see Caveats).
- **R10 push.** `-Users-rodrigoarista-Downloads-jobs/e1da5244-2967-4fa9-8488-50c1992014a3.jsonl:614`, `.../e76ec477-65df-4d5d-910d-a699cb67e2d1.jsonl:1005`, `.../2546879a-0e95-44bb-9130-275dcf61b5f9.jsonl:401`.
- **R8 / R9 (ml, .now).** jobs `9fc48513-21a8-4775-ac96-8e547aff871c.jsonl:2166` (2026-10-06T07:39), jobs `34f349a2-466d-45eb-bf5c-32979c5eeb43.jsonl:183` (2026-10-09T06:26, both missing), jobs `5477d2ec-f4c6-4208-9885-b6cb5f1216b1.jsonl:367` (2026-10-20T19:42, no `.now`/STATE).
- **R11a / R11c.** a: jobs `9fc48513-...jsonl:4515` (2026-10-08T17:08, codex-audit prompt without the report path); vir `2055fd88-...jsonl:1055`, `3ded7508-...jsonl:5216`. c: vir `2055fd88-...jsonl:220` (12 lines), `3ded7508-...jsonl:234` (30 lines), `4d5625f0-...jsonl:69153` (14 lines). Codex: `2026/10/16/rollout-2026-10-16T19-16-52-01a14737-f74c-78f1-92bd-173a53796cbf.jsonl:103` (309-line final message).
- **R12 200-line (in-flight).** jobs `7eb908f1-be39-43ba-ac4e-623ee1cd1922/subagents/agent-a11147859972044a0.jsonl:180` (257 lines roles_a.py), `.../agent-a764616c382cc5455.jsonl:304` (363 lines roles_b1.py), vir `4d5625f0-...jsonl:72414` (427-line index.html). Codex: `2026/10/16/...` virality `tts.py` 263 lines (`2026/10/15/rollout-2026-10-15T22-23-38-01a142bc-991a-7dc1-9026-7aa182cbbca5.jsonl:81`).
- **R17 `--no-verify`.** `...virality-pipeline/2055fd88-...jsonl:327` (2026-10-18T19:34), `:1094`, `:1478`. Also `3ded7508-...jsonl:5637` (2026-10-15T20:58).
- **R14 orientation edits.** jobs `ddf8c076-326c-448f-93d9-fc17fd43d38b/subagents/agent-a48fb8b1b1aeba019.jsonl:145` (2026-10-14T22:40), `2546879a-.../subagents/agent-a5cbdfa47a159a899.jsonl:444` (2026-10-15T16:26), `5477d2ec-.../subagents/agent-a12219289fb2a6706.jsonl:112` (2026-10-20T19:18).
- **R16 destructive candidates.** `...virality-pipeline/3ded7508-...jsonl:4539` (2026-10-15T15:57, root, `git checkout -- brands/intrn/brand.js`), `.../4b085843-.../subagents/agent-a42662770fc1509c8.jsonl:57` (2026-10-16T01:29), `.../3ded7508-.../subagents/agent-a482ff9aa81345993.jsonl:103` (`git stash`, 2026-10-15T17:43).
- **R0 forbidden types.** jobs `.../2e59a-e96b-4dd1-85fb-0000b671207f/subagents/agent-a70e4561c20b0b554.jsonl:45` (2026-10-07T18:09, general-purpose), `...agent-a296a91c83c49c84b.jsonl:15`, `...agent-aa8c545ba8bdf2862.jsonl:15` (no type).

## Did anything change since 2026-10-01?

| 10-01 gate | 10-01 | Now (10-06..10-20) | Change |
|---|---|---|---|
| G07 route-model.sh | 7 calls / 834 builder spawns (0.8%) | 94 calls / 500 builder+auditor spawns (19%); strict 26% followed, lenient 85%; 18 of 39 spawning files route at all | Better, still mostly skipped |
| G15 / R2 spec 4-5 fields | 18% all 4 (pooled), Claude 12%, Codex 31% | 10% Claude, 5% Codex (all 5 fields) | Worse or flat (field set differs: 5 now, REUSE added) |
| G13 REUSE / orient | Claude 7%, Codex 24% (incl. rg 261/411) | Claude 3.5%, Codex 36% | Codex up (semgrep counts now); Claude flat and worst |
| G18 audit after build | 72.5% loose | 73.5% any-family, 51.6% cross-family | Flat |
| G19 same-family review | 15% of audited codex builds | 62 of 283 builders only same-family-audited (22%) | Flat |
| G18 re-audit after REJECT | 151/152 (99%) | 182/196 (93%) | Flat, slightly lower |
| G23 spawn contract | path 76%, <=8 lines 61% (all spawns) | path 57%, <=8 lines 65% (builders/auditors only) | Return length flat; prompt path worse because jobs routines dominate |
| G21 check-all before commit | 0/28 Claude trees; 22/62 pooled | pre-commit runs check-all in vir and jobs (`.check-all.json`); root re-verification still 18/79 | Moved to the door for 2 repos, orchestrator habit unchanged |
| G16 200-line | 43% of edits grew >200 files; crossings 8.9/100 | 0 of 22 grew, 1 crossing in 135 virality source commits, 0 new >200 | **Fixed** by the pre-commit ratchet installed 10-01 (`641aaf0`) |
| G29 `ml record` | 17/152 roots (11%) | 12/85 roots (14%); 12/20 of committing roots | Flat |
| G09 not tracked now | | | |
| New: `--no-verify` | not measured | 73 commits, 22% of virality commits, 5 sessions | New hole in the one gate that works |
| Contract | git hooks installed in 6 repos | `.harness` strict mode set in none; so trellis and `.now.md` checks only warn | Gate armed halfway |

What changed in the harness since 10-01 (git log): pre-commit shim and ratchet (`641aaf0`), router wired into Codex launches (`66245e6`), FILE PLAN (`a9a6da5`), skill prune (`67ea14e`), context diet (U4-U10), hook retirements (`b369850`, `cf687c4`), codex builder/auditor pin (`aa541bb`). None of these touched the Agent-spawn path, which is where the biggest skips sit.

## Reading the numbers

1. **The only gate that works is the one at the commit door.** The 200-line rule went from 43% grown to 0%. Every other high-skip rule is a spawn-time or edit-time rule with no gate.
2. **The spawn prompt is the single leverage point.** R1 (route), R2 (spec), R11a (report path), REUSE (R15 evidence) and cross-family audit (R4b) all hang off the `Agent` tool call. One PreToolUse hook on `Agent` that requires a router `ID:` and the spec headings would move five rows.
3. **Arm what already exists.** `.harness` (trellis + `.now.md`), unregistered `git-destructive-guard.py` / `builder-fence.py` / `main-edit-guard.py` / `spawn-necessity.py` (global `settings.json` registers none of them; verified by grep), and a `--no-verify` deny are config changes, not new code. Hooks that block were not measured in the 10-03 audit, so start them in advise mode and re-run this scout.
4. **Not worth gating:** R7 (2%), R14 (2%), R5 (7%), R0 (fixed), R12 (fixed at the door).

## Caveats

- jobs has 1,295 subagent files because of inbox/CRM routines (Codex "inbox triage run", Claude research people). They are `claude`-type spawns that mostly do not build, so they inflate R11a/R11c and the R1 skip count (R1 is limited to builders and auditors). Interactive vs background roots were not split (turnOrigin: 53 sdk, 29 human, 13 none).
- Codex and Claude rows double count the same units (the Claude `codex` agent launches the rollout). "Mixed" is a rough pool, not a sum.
- R2 uses the plain words as a signal. A prompt with a differently formatted but equivalent spec scores as a skip (10-01 audit noted this: "EDITABLE FILES, ONLY THESE FOUR ... GOAL ..."). R15 relies on the Bash text, so an injected code map or Read of a map file does not count.
- R4b uses "next 10 spawns in the same file"; a builder in a nested subagent audited by the parent is a miss. R5 is lenient (any later audit spawn).
- R6 root: a commit made right after a builder's own passing run still counts as a skip. R8-R10 have n=20 and a repo bias (jobs).
- R16 is candidates only; targets were not adjudicated. R17 counts commit statements, including `&&`-chained multi-commit commands.
- Not measured: "reproduce / run twice" quality gates, spend authorization, `.artifacts` report content, builder overlap in the background, `claude`-type builder parallelism.
