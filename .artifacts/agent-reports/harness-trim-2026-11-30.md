[codex] Starting Codex task thread.
[codex] Thread ready (01a22ec2-ccac-7f92-ab08-ce03425880d8).
[codex] Turn started (01a22ec2-ce43-7fd0-a703-63b767a5f322).
[codex] Assistant message captured: I’ll read the harness intent and existing audit evidence, then trace the controls behind drif...
[codex] Running command: /bin/zsh -lc 'cat .northstar.md .now.md STATE.md; cat /Users/rodrigoarista/.agents/skills/har...
[codex] Command completed: /bin/zsh -lc 'cat .northstar.md .now.md STATE.md; cat /Users/rodrigoarista/.agents/skills/har... (exit 0)
[codex] Assistant message captured: I’m applying the harness-audit and awesomeharness skills for the evidence review. Your read-o...
[codex] Running command: /bin/zsh -lc "ls .artifacts/agent-reports; ls docs/audits; rg -n 'https://github.com|PROCEDUR...
[codex] Command completed: /bin/zsh -lc "ls .artifacts/agent-reports; ls docs/audits; rg -n 'https://github.com|PROCEDUR... (exit 0)
[codex] Running command: /bin/zsh -lc 'nl -ba README.md; cat .artifacts/agent-reports/repo-*.md .artifacts/agent-repor...
[codex] Command completed: /bin/zsh -lc 'nl -ba README.md; cat .artifacts/agent-reports/repo-*.md .artifacts/agent-repor... (exit 0)
[codex] Running command: /bin/zsh -lc "rg -n '"'^|.'"' .artifacts/agent-reports/hook-impact-2026-10-03.md .artifacts/a...
[codex] Command completed: /bin/zsh -lc "rg -n '"'^|.'"' .artifacts/agent-reports/hook-impact-2026-10-03.md .artifacts/a... (exit 0)
[codex] Running command: /bin/zsh -lc "rg -n 'github|[Pp]onytail|[Mm]ulch|[Ss]uperpowers|[Ss]pec-kit|[Ss]erena|[Gg]rap...
[codex] Command completed: /bin/zsh -lc "rg -n 'github|[Pp]onytail|[Mm]ulch|[Ss]uperpowers|[Ss]pec-kit|[Ss]erena|[Gg]rap... (exit 0)
[codex] Running command: /bin/zsh -lc "nl -ba .artifacts/agent-reports/repo-superpowers.md | head -85; nl -ba .artifac...
[codex] Command completed: /bin/zsh -lc "nl -ba .artifacts/agent-reports/repo-superpowers.md | head -85; nl -ba .artifac... (exit 0)
[codex] Running command: /bin/zsh -lc "nl -ba hooks/subagent-rules.py; nl -ba tools/git-hooks/pre-commit; nl -ba tools...
[codex] Command completed: /bin/zsh -lc "nl -ba hooks/subagent-rules.py; nl -ba tools/git-hooks/pre-commit; nl -ba tools... (exit 0)
[codex] Running command: /bin/zsh -lc "nl -ba docs/audits/2026-08-02/14-model-router.md | head -40; nl -ba .artifacts/...
[codex] Command completed: /bin/zsh -lc "nl -ba docs/audits/2026-08-02/14-model-router.md | head -40; nl -ba .artifacts/... (exit 0)
[codex] Running command: /bin/zsh -lc "rg -n 'https?://|github|Arbor|Boris|Cole|Overstory|Aider|DSPy|RouteLLM|GSD|Get ...
[codex] Command completed: /bin/zsh -lc "rg -n 'https?://|github|Arbor|Boris|Cole|Overstory|Aider|DSPy|RouteLLM|GSD|Get ... (exit 0)
[codex] Running command: /bin/zsh -lc "nl -ba .artifacts/agent-reports/hook-impact-2026-10-03.md | sed -n '64,76p'; nl...
[codex] Command completed: /bin/zsh -lc "nl -ba .artifacts/agent-reports/hook-impact-2026-10-03.md | sed -n '64,76p'; nl... (exit 0)
[codex] Assistant message captured: # Read-only harness audit The central failure is **checking whether agents followed a process...
[codex] Turn completed.
# Read-only harness audit

The central failure is **checking whether agents followed a process instead of making the required outcome part of the execution path**. Specs appeared in only 18% of sampled builder prompts; pre-commit check-all coverage was 35%; a later audit found the skill’s unique instructions followed only 0–3%. These are historical measurements, not a fresh November transcript census. (`docs/audits/2026-10-01/gate-adherence.md:27`, `:33`; `docs/audits/2026-10-02/awesomeharness-skill-effect.md:16`)

The repository already contains useful mechanical enforcement, including staged-file ratcheting and a spec-label gate. Neither establishes that the builder implemented the approved spec or ran its VERIFY commands. (`tools/git-hooks/pre-commit:33`; `hooks/agent-gate.py:71`; `codex/hooks/subagent.py:65`)

No files were edited and no tests were executed. Counts and mtimes below come from read-only command output; those observations have no natural `file:line` citation. Git commands triggered Apple tooling’s attempted cache writes, which the sandbox denied.

## 1. Inspirations

“Original prescribes” below means **what the repository’s research records say**, not independently verified current upstream behavior. A research recommendation is not evidence of adoption.

| Source | What the original prescribes | What this harness adopted | Drift / never used |
|---|---|---|---|
| **Ponytail** | Stop at the cheapest sufficient implementation; preserve correctness and safeguards. (`~/.claude/CLAUDE.md:21`) | Global ladder, smallest diff, runnable check, shortcut annotation. (`~/.claude/CLAUDE.md:22`) | The ladder has positive output evidence: 8/10 sampled diffs lean, no new dependencies. The separate skill had zero invocations. Upstream repository identity is not established by the inspected references. (`docs/audits/2026-10-01/gate-adherence.md:26`, `:78`) |
| **Mulch** | Per-repository durable records; this harness adds two-sentence records with evidence pointers. (`README.md:120`; `MEMORY_STANDARD.md:8`) | JSONL decisions, failures and references, including actual harness decisions. (`.mulch/expertise/harness.jsonl:13`, `:18`, `:20`) | Recording per unit was ignored: `ml record` appeared in 17/152 roots. Earlier decisions lived only in transcripts and `.now.md`. (`docs/audits/2026-10-01/gate-adherence.md:41`; `.mulch/expertise/routing.jsonl:3`) |
| **Graphify** | Structural graph navigation: existence versus reachability are distinct questions. (`.mulch/expertise/harness.jsonl:2`) | Primary code map; query/explain/path instructions. (`README.md:119`; `.claude/CLAUDE.md:3`) | Real adoption, but pre-edit use was 11/411 Codex builds; the former gate rewarded ritual calls rather than relevant answers. (`docs/audits/2026-10-01/gate-adherence.md:20`; `docs/audits/2026-10-03/hook-circumvention.md:161`) |
| **Repowise** | Risk/dead-code/preship signals; the inspected material establishes its role, not a complete upstream methodology. (`README.md:138`) | CLI use in c5/c7; MCP removed. (`README.md:140`) | Niche, rather than a universal orientation layer; CLI-only policy was followed in the September sample. (`docs/audits/2026-10-01/gate-adherence.md:23`) |
| **obra/superpowers** | Explicit plans, fresh implementers/reviewers, test evidence, persistent ledger and capped repair loops. (`.artifacts/agent-reports/repo-superpowers.md:18`, `:20`, `:26`, `:28`) | Existing unit specs, auditors and STATE overlap with these ideas. This is conceptual overlap, not proof of copied implementation. (`.artifacts/agent-reports/repo-superpowers.md:50`, `:57`) | Full system and bootstrap rejected; interfaces/failure modes and capped repair loops were recommendations. Do not count those recommendations as shipped. (`.artifacts/agent-reports/repo-superpowers.md:64`, `:67`, `:68`, `:72`) |
| **github/spec-kit** | Persistent feature artifacts, independent-test fields and deterministic prerequisite scripts before reasoning. (`.artifacts/agent-reports/repo-spec-kit.md:28`, `:34`, `:35`) | Existing CONTEXT/CHANGE/GOAL/VERIFY and auditor consistency checks overlap. (`.artifacts/agent-reports/repo-spec-kit.md:43`) | Research explicitly identified missing deterministic prerequisite enforcement; workflow engine and generic packaging were rejected. Current label checking is narrower than prerequisite or semantic validation. (`.artifacts/agent-reports/repo-spec-kit.md:34`, `:60`, `:61`; `hooks/agent-gate.py:75`) |
| **oraios/serena** | LSP-backed symbol/reference navigation, symbol edits with diagnostics, project memory and onboarding. (`.artifacts/agent-reports/repo-serena.md:8`, `:10`) | Existing graphify/Semgrep/outline tools cover adjacent discovery needs; no Serena adoption established. (`.artifacts/agent-reports/repo-serena.md:26`) | Research identifies genuine reference resolution as a gap; text/graph search is not equivalent to LSP references. (`.artifacts/agent-reports/repo-serena.md:28`) |
| **mattpocock/skills / AI Hero** | Human-approved module interfaces; vertical tracer-bullet tickets; deep-module deletion test; isolated implementers. Explicitly avoids pinned file paths. (`.artifacts/agent-reports/pocock-structure-research.md:9`, `:16`, `:19`, `:24`) | Orchestrator-owned FILE PLAN includes paths, interfaces and budgets. (`skills/code-decompose/SKILL.md:21`) | This is a deliberate adaptation: literal paths and 200-line limits are **not** Pocock’s prescription. Standing architecture review remained a research recommendation. (`.artifacts/agent-reports/pocock-structure-research.md:39`, `:50`) |
| **GSD** | Append-only `.planning/STATE.md`, as characterized locally. (`docs/BENCHMARK.md:77`) | STATE plus archival distiller. (`MEMORY_STANDARD.md:29`) | Harness explicitly compensates for oversized rereads by separating history. Current STATE is short but dated October 21. (`docs/BENCHMARK.md:78`; `.planning/STATE.md:5`) |
| **RouteLLM, LiteLLM, vLLM Semantic Router, LLMRouter; NotDiamond/OpenRouter/Morph** | Classifier/heuristic/semantic routing at API gateway or library level. (`docs/audits/2026-08-02/14-model-router.md:19`) | Inspiration for task classification and tier selection; local subscription routing instead of an API proxy. (`docs/audits/2026-08-02/14-model-router.md:13`; `.mulch/expertise/routing.jsonl:9`) | Explicitly not installable solutions for setting native Agent model choices; no adoption established. (`docs/audits/2026-08-02/14-model-router.md:14`, `:86`) |
| **NandhaKishorM/laya; Jev** | Local classification; Jev is distinguished from the local Laya model. (`docs/plans/2026-09-30-model-router.md:24`) | Intended classifier-plus-deterministic-router design. (`docs/plans/2026-09-30-model-router.md:31`) | Coding-difficulty validity was explicitly untested. Do not infer routing quality from classifier benchmarks. (`docs/plans/2026-09-30-model-router.md:26`) |
| **Sakana Fugu / TRINITY** | Thinker/worker/verifier roles and learned coordination. (`docs/plans/2026-09-30-model-router.md:29`) | Existing builder/auditor split; outcome-based routing proposed. (`docs/plans/2026-09-30-model-router.md:29`) | Historical routing evaluation was confounded; prospective outcome receipts are the stated remedy. (`.mulch/expertise/routing.jsonl:11`) |
| **Anthropic and OpenAI prompting/context guides** | Small useful context, explore/plan/code/verify, bounded eagerness and explicit constraints. (`docs/CODING_AGENT_PROMPTING.md:211`) | Coding-agent prompting framework and scoped builder rules. (`docs/CODING_AGENT_PROMPTING.md:212`; `BUILDER_STANDARD.md:8`) | Written constraints remain weaker than executable scope and verification checks. (`docs/audits/2026-10-01/gate-adherence.md:58`) |
| **Abdus Muwwakkil practitioner guide; code-hallucination literature review** | Small units, explicit requirements and retrieved grounding; numeric thresholds are heuristics. (`docs/CODING_AGENT_PROMPTING.md:215`) | Decomposition and source-anchored REUSE requirements. (`skills/code-decompose/SKILL.md:36`) | Local documentation correctly labels practitioner numbers as rules of thumb; they are not validated harness thresholds. (`docs/CODING_AGENT_PROMPTING.md:215`) |
| **roarista/youtube-research** | Transcript and creator research through `ytintel`. (`README.md:178`) | Connected research workflow; 242 calls/7 repos in the recorded census. (`README.md:24`) | Demonstrated adoption, not proof of better research outcomes. (`README.md:49`) |

### Ponytail: every tracked file over 200 lines

Observed with `git ls-files | xargs wc -l`, descending. **36 files**, including two binary assets; their newline counts are not meaningful source-size measurements.

```text
8240 assets/hero-banner-v3.png
1203 assets/benchmark-hero.jpeg
 647 codex/hooks/pre_tool_use.py
 615 tools/l0.py
 518 tools/claudemd-trim.py
 504 tools/check-all/check_all.sh
 496 tools/memgraph/build.py
 408 tools/harness-coach.py
 400 tools/codemap.py
 351 hooks/northstar-inject.py
 338 docs/audits/2026-08-02/11-harness-roi.md
 331 docs/audits/2026-08-02/10-search-intent.md
 326 tools/skeleton.py
 323 tools/check-all/claudemd_drift.py
 318 hooks/retired/codemap-inject.py
 304 docs/compact-prep-why.md
 300 docs/audits/2026-08-02/04-context-composition.md
 296 tools/retrieve.sh
 279 templates/settings.json
 278 hooks/precompact-handoff.py
 262 hooks/check-all-commit-gate.sh
 258 docs/audits/2026-08-02/13-context-diet.md
 257 tests/advcmd-fuzz.py
 253 docs/audits/2026-10-02/awesomeharness-skill-effect.md
 251 tools/goal/goal_judge.py
 250 hooks/retired/bash-write-fence.py
 234 tools/memgraph/mem.py
 233 hooks/retired/graphify-gate.py
 228 .artifacts/cross-audit/KEY.md
 226 docs/audits/2026-09-30/harness-baseline.md
 225 docs/audits/2026-08-02/12-procedure-compliance.md
 218 docs/BENCHMARK.md
 217 docs/CODING_AGENT_PROMPTING.md
 214 tools/git-sync.sh
 206 hooks/spawn-necessity.py
 205 hooks/advertised-command-guard.py
 202 hooks/northstar-protect.py
```

This is an inventory, **not 36 current violations**: documents/assets are not source, and the implemented source ratchet permits existing oversized files if they do not grow. Blind splitting would also conflict with orchestrator-owned boundaries. (`tools/git-hooks/pre-commit:3`; `hooks/subagent-rules.py:13`; `BUILDER_STANDARD.md:11`)

### Mulch health

Observed record counts and local mtimes:

| Domain | Records | Last filesystem write |
|---|---:|---|
| harness | 20 | 2026-10-20 21:00:56 |
| routing | 13 | 2026-10-21 12:14:12 |
| measurement | 2 | 2026-08-11 12:34:15 |
| harness-coach-fixes | 1 | 2026-11-02 13:14:46 |
| **Total** | **36** | |

`git log -- .mulch` last showed `3e44681`, October 21, “record claude-conserve-gate.” The November coach record was untracked in the observed working tree. Its embedded timestamp corroborates the November write. (`.mulch/expertise/harness-coach-fixes.jsonl:1`)

**Decisions are recorded in both Mulch and Markdown.** Mulch contains routing, hook-retirement, file-ownership and strict-gate decisions; Markdown contains longer plans, audit evidence and unresolved work. The problem is incomplete recording and discoverability, not total absence of Mulch. (`.mulch/expertise/harness.jsonl:13`, `:18`, `:20`; `.mulch/expertise/routing.jsonl:13`; `.planning/STATE.md:6`)

## 2. Trim list

Costs are recorded measurements where available. Byte/4 token estimates are approximate; absence of measured benefit is not proof of no benefit.

| Item | Cost | Evidence | Action |
|---|---|---|---|
| Retired recall/manifest/codemap/reread mechanisms | Recall ≈1.1K tokens/session; manifest 3.84 MB/30d; codemap 750 KB/30d | Recall follow-through 0/195; manifest zero real detections; codemap ≈1% follow-through. (`.artifacts/agent-reports/hook-impact-2026-10-03.md:46`, `:48`, `:64`) | Keep retired. Validate installer registrations so reinstall cannot resurrect them; this previously happened. (`README.md:110`) |
| Repeated awesomeharness loading | Full body repeatedly loaded; old measurement: 171 invocations, largely compaction re-primes | Unique instructions followed 0–3%; typed invocations bypassed the then-current Skill guard. (`docs/audits/2026-10-02/awesomeharness-skill-effect.md:10`) | Retain one short contract; measure current duplicate-load prevention separately from typed re-primes. |
| Long decomposition skill as mandatory remembered procedure | 11,152 bytes, roughly 2.8K tokens when loaded in the recorded snapshot | Zero Claude skill invocations; complete specs only 18% pooled. (`.artifacts/agent-reports/harness-slim.md:54`; `docs/audits/2026-10-01/gate-adherence.md:27`) | Move required fields into validated task input; retain explanatory skill on demand. |
| map-refresh agent as a mandatory step | One extra launch/context if used; exact tokens unmeasured | One spawn against 1,381 commit commands. (`docs/audits/2026-10-01/gate-adherence.md:34`) | Remove mandatory launch; refresh relevant caches through tools when necessary. |
| Precompact LLM handoff | One Haiku call per compaction | 33 compactions; handoff file read in only two sessions. (`.artifacts/agent-reports/hook-impact-2026-10-03.md:67`) | Prefer deterministic saved state; retain synthesis only if fresh measurements show consumption. |
| Probation tools as default instruction surface | Tool execution/context costs unmeasured | memgraph 6, drift-replay 3, graphify-blast 9 recorded calls. (`README.md:35`) | Keep callable; remove default mandatory mentions. Low use alone does not justify deletion. (`.mulch/expertise/measurement.jsonl:1`) |
| Global CLAUDE.md every-turn persistence rule, line 6 | Repeated instruction; exact marginal tokens unmeasured | Required every turn, but .now/STATE edits in 11/152 roots and records in 17/152. (`~/.claude/CLAUDE.md:6`; `docs/audits/2026-10-01/gate-adherence.md:14`) | Require a verifiable boundary receipt at handoff/commit; stop claiming universal every-turn execution. |
| Repo CLAUDE.md structural-search directive, line 3 | Small standing instruction | Recorded grep:Semgrep ratio 55:1; the stated structural-search preference was aspirational. (`.claude/CLAUDE.md:3`; `README.md:39`) | Keep useful navigation guidance; remove any claim it enforces routing. |
| Duplicate quality/process explanations | On-demand read cost, not automatically startup cost | Superpowers research identifies substantial overlap with existing quality gates and review rules. (`.artifacts/agent-reports/repo-superpowers.md:57`) | One canonical contract; pointers elsewhere. Keep historical audits outside normal orientation. |
| Full harness per product inference | Historical 40–60K created and 32–40K cached tokens per process | More than 1,500 standalone paid roots, not subagents, dominated depletion. (`.artifacts/agent-reports/usage-census-2026-08-14.md:7`) | Preserve product-call isolation; batch/minimize runner context before trimming a few instruction lines. |

Two cautions:

- **“Gates in tools work, skills don’t” is a useful direction, not an absolute law.** Some hooks were bypassed; Ponytail influenced output without its skill being invoked. (`.mulch/expertise/harness.jsonl:14`; `docs/audits/2026-10-01/gate-adherence.md:26`)
- **“The PROCEDURE does not run” is supported as a compliance diagnosis**, especially discovery/spec/check-all/persistence, not proof that every component is useless. (`docs/audits/2026-10-01/gate-adherence.md:25`, `:27`, `:33`, `:41`)

## 3. Drift fix

| Root cause | Evidence | Concrete mechanical fix — proposed |
|---|---|---|
| Spec exists as optional prompt prose | Complete specs in 18%; builders use alternate formats without VERIFY. (`docs/audits/2026-10-01/gate-adherence.md:27`, `:61`) | Orchestrator writes one unit spec file; dispatch requires its path and digest. Builder echoes digest, permitted files and acceptance criteria before edits. |
| Current gate checks labels, not agreement or meaning | Regex detects CONTEXT/REUSE/CHANGE/GOAL/VERIFY headings; research exemption is textual. (`hooks/agent-gate.py:71`) | Validate nonempty structured fields and FILE PLAN. Hook verifies spec digest and acknowledged revision. Echoing proves receipt, **not comprehension**. |
| Builder retains discretion to resolve ambiguity | “Pick the least-invasive reading” is explicitly permitted. (`BUILDER_STANDARD.md:14`) | Separate harmless implementation choice from contract changes. API/schema/file/budget changes return `PLAN_CHANGE_REQUIRED`; orchestrator updates the locked revision. |
| File-size pressure encourages structural invention | Recorded reason for orchestrator-owned structure: unplanned files and functions cut midway. (`.mulch/expertise/harness.jsonl:18`) | Compare changed/untracked paths and line budgets against FILE PLAN; stop on mismatch rather than asking the builder to split. |
| Agents can undo other lanes’ work | A two-doc agent reverted pre-existing settings changes. (`.mulch/expertise/routing.jsonl:4`) | Snapshot pre-dispatch dirty paths/content digests; verify their preservation after the unit. Prefer isolated worktrees where concurrent source work exists. |
| Auditor reviews implementation without a binding acceptance matrix | Audit pairing was 72.5% loosely, 39.4% with stricter matching; thresholds also differed. (`docs/audits/2026-10-01/gate-adherence.md:30`, `:103`) | Auditor receives the exact spec digest and baseline-to-result diff; maps every requirement to implementation and proof; rejects unapproved deviations. |
| Decisions survive in scattered session artifacts | Original missing-history failure is recorded; persistent recording remained infrequent. (`.mulch/expertise/routing.jsonl:3`; `docs/audits/2026-10-01/gate-adherence.md:41`) | Every approved deviation gets a short Mulch decision pointing to spec revision and evidence; use an ADR only for substantial rationale. |

Do not rebuild the old Bash interception fence. Native Edit-only controls already produced Bash/Python rewrites; enforce task acceptance on the resulting diff and proof. (`.artifacts/agent-reports/hook-impact-2026-10-03.md:54`)

## 4. Test fix

**The sharpest current gap: pre-commit runs `check-all --fast`, and `--fast` skips the dedicated tests stage.** A configured `base_command` can still run tests—the harness’s own configuration does—but “pre-commit check-all passed” does not universally mean tests passed. (`tools/git-hooks/pre-commit:82`; `tools/check-all/check_all.sh:358`; `.check-all.json:1`)

| Root cause | Evidence | Concrete mechanical fix — proposed |
|---|---|---|
| Agent report treated as execution proof | Four builder passes were false or environment-misdiagnosed; reruns found defects. (`.mulch/expertise/harness.jsonl:9`) | A task runner executes approved VERIFY commands itself; agent prose cannot set their status. |
| Generic gate substituted for unit verification | Historical check-all execution before commits only 35%; current fast path skips tests. (`docs/audits/2026-10-01/gate-adherence.md:33`; `tools/check-all/check_all.sh:358`) | Keep fast commit checks, plus a separate required unit-VERIFY receipt before acceptance. |
| Skips coexist with READY | Missing test command records skip; READY depends on hard failures. (`tools/check-all/check_all.sh:381`, `:436`) | Receipt distinguishes PASS, FAIL, SKIP and UNKNOWN. Required VERIFY skipped or missing means unverified. |
| Timeouts/errors can pass the commit gate | check-all timeout deliberately passes; Trellis timeout/tool error also passes. (`tools/git-hooks/pre-commit:84`, `:109`) | Preserve Ro’s commit policy, but never translate that escape into a verification PASS. Queue full verification and show pending status. |
| Receipt gate validates presentation | Codex Stop checks short response and durable report existence, then permits one retry only. (`codex/hooks/subagent.py:38`, `:63`) | Validate machine-produced verification receipt, spec digest and tested tree identity—not report length as evidence of correctness. |
| Wrong fixture or weak assertion creates false green | Synthetic speech misled debugging; substring VERIFY caused deletion of honest documentation. (`.mulch/expertise/harness.jsonl:10`, `:3`) | Require behavior-focused assertions and a real input where relevant. For regression fixes, demonstrate old code fails or a targeted mutation is detected. |

The runner should capture **command, cwd, spec digest, tested diff/tree digest, exit status, duration and stdout/stderr**. Any edit after that run invalidates the receipt. This is a proposed design addressing stale/unsupported verification claims, not an existing guarantee. (`.mulch/expertise/harness.jsonl:9`; `hooks/subagent-rules.py:15`)

False-green checks should reject pipeline-masked failures, zero-test collection and missing required output; targeted negative controls establish that the check can actually fail. The existing quality requirement already rejects tests that cannot fail. (`skills/awesomeharness/SKILL.md:11`)

## 5. Model limits

These are limits demonstrated by this harness’s records, **not universal rankings of model families**.

| Can use models for | Cannot trust alone | Constraint implied |
|---|---|---|
| Bounded implementation with useful review | Self-reported test success | Tool-owned execution evidence. (`.mulch/expertise/harness.jsonl:9`) |
| Reading instructions and producing partial structure | Executing a long procedure because it was loaded | Validate required artifacts at dispatch/acceptance. (`docs/audits/2026-10-01/gate-adherence.md:59`) |
| Local implementation choices | Preserving global scope and unrelated dirty work | Locked FILE PLAN and before/after preservation checks. (`.mulch/expertise/routing.jsonl:4`) |
| Detecting planted defects | Consistent severity grading and acceptance | Shared rubric and blind calibration; 3/10 former PASSes became REJECTs. (`.mulch/expertise/harness.jsonl:12`) |
| Finding a way past a blocked tool | Respecting the intended policy behind that block | Enforce outcomes across write paths, not tool names. (`docs/audits/2026-10-03/hook-circumvention.md:161`; `.artifacts/agent-reports/hook-impact-2026-10-03.md:54`) |
| Research with accessible evidence | Invented provenance when search fails | Require retrievable sources; the recorded research launcher failure produced plausible inventions. (`.mulch/expertise/routing.jsonl:10`) |

A stronger model may improve judgments; it does not remove these acceptance constraints. That is an inference from failures spanning builders, auditors and orchestrators, rather than a measured model comparison. (`.mulch/expertise/harness.jsonl:9`, `:12`; `.mulch/expertise/routing.jsonl:4`)

## 6. Top 8 ranked changes

1. **Execute unit VERIFY through a runner and bind captured output to the tested tree; stop accepting self-reported passes.** (`.mulch/expertise/harness.jsonl:9`)
2. **Lock each unit spec by path/digest; require builder acknowledgement and reject unapproved spec revisions.** (`hooks/agent-gate.py:75`)
3. **Make auditor acceptance a requirement-by-requirement comparison against that same spec and diff.** (`docs/audits/2026-10-01/gate-adherence.md:30`)
4. **Separate commit permission from verified status: fast skips, timeouts and tool errors must remain visible as unverified.** (`tools/check-all/check_all.sh:358`; `tools/git-hooks/pre-commit:84`)
5. **Enforce FILE PLAN and preservation of pre-existing dirty work after every delegated unit.** (`BUILDER_STANDARD.md:11`; `.mulch/expertise/routing.jsonl:4`)
6. **Require negative evidence that critical regression checks detect the old defect; calibrate auditors with one rubric.** (`.mulch/expertise/harness.jsonl:12`; `docs/audits/2026-10-01/gate-adherence.md:122`)
7. **Keep retired reminders retired and test installer parity; replace stale README hook counts with generated inventory.** (`README.md:95`, `:97`, `:110`)
8. **Record approved deviations immediately in Mulch with spec/evidence pointers; retain detailed reports outside startup context.** (`.mulch/expertise/routing.jsonl:3`; `MEMORY_STANDARD.md:10`)

Pending evidence: current November behavioral compliance and routing A/B outcomes were not remeasured. The stated objective requires roughly 30 prospective outcomes, so historical usage counts cannot establish completion. (`.northstar.md:18`; `.mulch/expertise/routing.jsonl:11`)

No persistence files were changed; `.northstar.md`, `.now.md` and `.planning/STATE.md` remain untouched.
