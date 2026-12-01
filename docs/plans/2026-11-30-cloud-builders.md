# Plan: cloud builders + verified harness (2026-11-30)

Goal: local laptop runs only the orchestrator (plan, route, audit, merge). Builders run in the cloud.
Every unit is spec-locked and machine-verified. No new spend: Max 20x + ChatGPT Pro only.

Evidence: `.artifacts/agent-reports/harness-trim-2026-11-30.md` (audit), reel transcript (Isaac Dyor:
compute / external state / verify loop; keep it simple).

## Facts (verified 2026-11-30)
- `claude --cloud "<prompt>"` (+ `--environment <id>`) starts a cloud VM session; uses Max quota, no VM fee.
  Clones the pushed GitHub branch (uncommitted/untracked never arrive). Returns a branch/PR.
  `claude --teleport <id>` pulls it local; `/tasks` monitors.
- `codex cloud exec --env <ENV> [--attempts N] "<prompt>"`; `codex cloud status|diff|apply <id>`.
  Shares the Codex 5h window with local Codex. `apply` writes the diff locally (no branch).
- Cowork-in-cloud for coding: UNVERIFIED. Not in the plan.
- Gemini shim: exits 0, prints nothing. Broken; out of the builder pool until fixed.

## Shape
```
local orchestrator (Claude, this laptop)
  1 write unit spec -> .planning/units/<id>.md (+ sha256) ; mulch record if it is a decision
  2 git push branch unit/<id>
  3 dispatch: route-model.sh picks family
       Claude -> claude --cloud --environment <env> "<spec path + rules>"
       Codex  -> codex cloud exec --env <env> "<spec path + rules>"
  4 builder (cloud): reads spec, echoes digest, builds, runs VERIFY, pushes branch
  5 local: tools/verify-run.sh <id> re-runs VERIFY on the returned branch -> receipt
  6 cross-family auditor checks diff vs spec, requirement by requirement
  7 merge; fmr outcome; mulch decision for any approved deviation
```
State lives in files + git (spec, receipt, mulch, branch), never only in a transcript.

## Units (build order; each ≤200 lines, one PR)
| # | Unit | Fixes | Verify |
|---|---|---|---|
| U1 | `tools/verify-run.sh`: run a spec's VERIFY block, write `.artifacts/receipts/<id>.json` {cmd, exit, tree sha, spec sha, stdout tail}; SKIP/timeout = UNVERIFIED | untested features | test with a spec whose VERIFY fails -> exit≠0; passes -> receipt PASS |
| U2 | Spec lock: `.planning/units/<id>.md` template + sha; `hooks/agent-gate.py` requires spec path+sha in dispatch; `BUILDER_STANDARD.md:14` replaced by `PLAN_CHANGE_REQUIRED` return | plan drift | gate test: missing/mismatched sha blocked |
| U3 | `tools/dispatch-cloud.sh <id>`: push branch, call `claude --cloud` or `codex cloud exec` per router, log session id into the spec file | local CPU | dry-run prints exact command; one real smoke unit |
| U4 | Auditor prompt = spec requirements as checklist + receipt + diff; out-of-plan files = REJECT | drift | planted-defect calibration (3 cases) |
| U5 | pre-commit: `--fast` result labelled "committable", not "verified"; receipt required for "verified" | false green | gates test |
| U6 | Trim: drop awesomeharness re-prime after compact, mandatory map-refresh, precompact Haiku handoff, every-turn persistence line; shrink code-decompose to the spec template | context/CPU | startup token count before/after |
| U7 | Split top source files >200 lines (pre_tool_use.py 647, l0.py 615, claudemd-trim.py 518, check_all.sh 504) only when touched | ponytail | existing tests green |

U1+U2 first (everything else depends on them). U3 is the speed win; can run in parallel with U1/U2 once U2's spec format exists.

## One-time setup (Ro)
1. claude.ai/code -> create a cloud environment per active repo (awesome-harness, Intrnv3, ...):
   setup script installs deps (+ trellis/semgrep if needed); network Limited; secrets as network secrets, not env vars.
2. chatgpt.com/codex -> matching Codex environments; note env ids.
3. Repos must be pushed to GitHub (they are).

## Cost control
- Cloud = same quotas, zero extra $. Router keeps choosing by headroom (`fmr status`).
- Cap parallel cloud builders at 5 (raised 2026-11-30 after U1-U10: 7 pass, 2 pass-with-fixes, 1 reject on first audit); `--attempts 1` on Codex (best-of-N burns quota).
- Local session stays thin: no local builders, no local test runs except U1 receipt check.

## Success metric (30 units, per .northstar.md)
- receipts PASS on first audit ≥70%; auditor REJECT for out-of-spec edits → trend down
- wall-clock per unit vs October baseline; local CPU idle while builders run
- zero "tests pass" claims without a receipt
