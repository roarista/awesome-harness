# Cleanup caller verification (2026-12-01)

Scope: Unit B and Unit C of clutter-and-source-fit-2026-12-01.md, plus harness-coach (5 paths) and docs/HOW_TO_CALL_BUILDERS.md.
Read-only. Nothing edited. The only file written is this report.
`~/.claude/jobs/be10d9dd/tmp/cleanup-paths.txt` is a single backticked line (0 newlines), so the paths below come from Unit B/C rows themselves.

Totals: 46 entries. SAFE 31, UNSAFE 7, UNSURE 8.

## What I searched
- Branches: main plus 6 local and 13 origin branches. U11 and U12 are not fetched locally, so I read their diffs through `gh api compare`.
  - U11 touches `tools/route-model.sh` and `tests/test_route_dispatch.sh`.
  - U12 touches `skills/awesomeharness/SKILL.md` and `codex/skills/awesomeharness/SKILL.md`.
  - U1, U2 and U3 carry unique commits but touch none of the candidates.
  - The only hit in any branch is `tools/route-model.sh:128` (U11 area), which cites `docs/audits/2026-08-02/14-model-router.md`.
  - One worktree only (main). Stash list is empty.
- `~/.claude`:
  - `settings.json` registers none of the candidate hooks (I read every `"command"` line).
  - Also searched `CLAUDE.md`, `tools/`, `hooks/`, `skills/`, `agents/`, `commands/`.
  - Live copies of many candidates still exist under `~/.claude/{hooks,tools}` (contract-nudge, spawn-necessity, phantom-edit-guard, main-edit-guard, advertised-command-guard, kill-stuck-sessions, goal_judge, desc-bytes, gemini-opencode, claudemd-trim, harness-coach, launchd/). Deleting the repo copy does not touch them.
  - `settings.json.bak*` files hold only old registrations and were ignored.
- `~/.codex`: AGENTS.md, config.toml, skills, hooks. No hits.
- Schedulers:
  - LaunchAgents: com.ro.harness-scout (runs `~/.claude/tools/run-harness-scout.sh`), codex-broker-sweeper and disk-cleaner. No candidate is referenced. No coach or engineering-harness-audit plist is installed.
  - `launchctl list` shows no coach job.
  - crontab: memgraph and yumm only.
- 31 other git repos under `~/Downloads`: rg for basenames and `awesome-harness/<path>`, plus `.check-all.json` and `.git/hooks`.
  - Real hits: free-model-router (below).
  - Doc-only hits: virality-pipeline and Consulting agent reports mention bash-write-fence, recall-inject and similar as past events. `jobs/outreach/demos/LOOM-SCRIPTS.md:22` mentions the harness-coach report.
  - Other repos' git hooks only call `tools/git-hooks/install.sh`.
- Transcripts: 2494 `~/.claude/projects/*/*.jsonl` files modified in the last 14 days.
  - I excluded 8 sessions that are themselves this cleanup audit.
  - Sessions with a Bash `command` that ran any candidate path (hooks/retired, contract-nudge, spawn-necessity, phantom-edit-guard, main-edit-guard, advertised-command-guard, kill-stuck-sessions, goal_judge, disk-report, state-budget-selftest, desc-bytes, gemini-opencode, tools/launchd, claudemd-trim, test_coach_fixes, taskset, HOW_TO_CALL): 0.
  - harness-coach: 1 session, an `ls` of a dir named harness-coach.
  - Read/Glob tool calls on the candidates: 0.
  - Plain mentions are more common (claudemd-trim 12, harness-coach 13, precompact-handoff 17). They come from skill bodies, CLAUDE.md pointers and injected text, not from execution.
  - On Nov 23 the weekly harness-scout loaded the harness-intel skill (see claudemd-trim below).

## Verdicts

| # | Path | Verdict | Evidence |
|---|---|---|---|
| 1 | hooks/.bak-contextdiet/ | SAFE | Only comments name it: `hooks/retired/coding-routing-guard.{sh,py}` ("Revert:"). `skill-reinject-guard.py:17` cites `settings.json.bak-contextdiet`, a different file. |
| 2 | hooks/retired/ 15 .py/.sh files (not precompact-handoff) | SAFE | `scripts/merge_settings.py:70-80` strips by name only, never opens the paths. No test, installer or `install.sh` copy of the dir. Live `~/.claude/hooks/retired/` is a separate copy. |
| 3 | hooks/retired/precompact-handoff.py | UNSURE | `.claude/CLAUDE.md:5` and `docs/claude-md-rationale.md:32` cite `hooks/precompact-handoff.py:34`. That path does not exist in the repo. Line 34 of the retired copy is `MODEL = "claude-haiku-4-5"`, so it is the only in-repo target. Deleting leaves the pointer unresolvable in the repo; fix both to `~/.claude/hooks/` or `tools/drift-replay.py` first. |
| 4 | hooks/retired/README.md (move to docs/retired-hooks.md) | UNSURE | `README.md:110` links `hooks/retired/README.md`. Also named in `.planning/units/U6-trim.md` and `scripts/merge_settings.py:70`. Update the link when moving. |
| 5 | hooks/contract-nudge.py | SAFE | Unregistered in live `settings.json`. Only mentioned in its own file and archived STATE-ARCHIVE. |
| 6 | hooks/spawn-necessity.py | SAFE | Same as #5. |
| 7 | hooks/phantom-edit-guard.py | SAFE | Same. A comment in `main-edit-guard.py` references it. |
| 8 | hooks/main-edit-guard.py | SAFE | Unregistered. Only a comment at `tools/run-harness-scout.sh:5`, plus archived `.planning/HARNESS_DIRECTION.md`. No import (hyphenated name). Optional comment fix at `tools/run-harness-scout.sh:5`. |
| 9 | hooks/advertised-command-guard.py | SAFE | Only caller is `tests/advcmd-fuzz.py:15`, which targets the LIVE copy `~/.claude/hooks/advertised-command-guard.py`, not the repo copy. |
| 10 | .scratch/advertised-command-guard.py | SAFE | Duplicate, no callers. |
| 11 | tests/advcmd-fuzz.py | SAFE | Not run by pre-commit, `check_all.sh` or `.check-all.json` (that file runs subagent-rules, test_gates2 and agent-gate selftests). |
| 12 | hooks/kill-stuck-sessions.sh | SAFE | No caller in repo, `~/.claude`, `~/bin`, `~/.local/bin` or LaunchAgents. |
| 13 | tools/goal/goal_judge.py | SAFE | Only the retired skill `~/.claude/skills-retired/2026-10-03/goal/SKILL.md` names it. |
| 14 | tools/disk-report.sh | SAFE | Zero references anywhere. The disk-cleaner job does not use it. |
| 15 | tools/state-budget-selftest.py | SAFE | Zero references. `install.sh:84` globs `tools/*.py` for chmod only. |
| 16 | tools/desc-bytes.py | SAFE | Zero references. |
| 17 | tools/gemini-opencode.sh | SAFE | `~/bin/gemini` shim does not reference it. Only archived `.planning/HARNESS_DIRECTION.md` mentions it. |
| 18 | tools/launchd/ (3 files) | SAFE | Not installed, no job loaded. Referenced by archived STATE-ARCHIVE and the dir itself. |
| 19 | tools/claudemd-trim.py | UNSAFE | `skills/harness-intel/SKILL.md:24` and the live `~/.claude/skills/harness-intel/SKILL.md:24` run `python3 ~/.claude/tools/claudemd-trim.py <repo>` as the Mode A pre-pass. The weekly harness-scout job loaded this skill on Nov 23. Remove or retarget that skill step before deleting. |
| 20 | tools/harness-coach.py | SAFE | No scheduler, no executing caller. Doc-only: `skills/harness-intel/SKILL.md:57`, `hooks/harness-usage-telemetry.py:5` docstring, `jobs/outreach/demos/LOOM-SCRIPTS.md:22`. Its live copy and `harness-coach.out.log` (last Nov 2) stay. |
| 21 | tools/harness-coach.workstyle.md | SAFE | Read only by the coach. |
| 22 | templates/com.awesomeharness.harness-coach.plist | SAFE | Template only. `install.sh` does not copy it. |
| 23 | tests/test_coach_fixes.py | SAFE | Not in the gate. Imports only the coach. |
| 24 | .mulch/expertise/harness-coach-fixes.jsonl | UNSURE | `.mulch/mulch.config.yaml:6` lists the domain. I copied `.mulch` to a temp dir and removed the jsonl: `ml doctor` reports "Domain in config but no JSONL file exists" (warning, 0 failed). Removing the config line gives a clean 7 passed, 3 warnings, same as baseline. Delete the file and the config line together. |
| 25 | scripts/gen_benchmark_svg.py | SAFE | Only produces `assets/benchmark.svg`. |
| 26 | assets/benchmark.svg, hero.svg, benchmark-hero.jpeg | SAFE | `README.md:2` uses only `hero-banner-v3.png`. One plan line wants the jpeg restored (`.planning/LIGHTWEIGHT-HARNESS-PLAN.md:97`), but the README has no such section and the plan is being archived. |
| 27 | .artifacts/router/taskset.jsonl (MOVE) | UNSAFE | `free-model-router/fmr/label_run.py:16` hard-codes `TASKSET_PATH = /Users/rodrigoarista/Downloads/awesome-harness/.artifacts/router/taskset.jsonl` as the default (`FMR_TASKSET` overrides). Also `free-model-router/docs/route-eval-2026-10-03.md:41`. Gitignoring it in place is safe; moving it breaks `label_run` unless the constant or `FMR_TASKSET` is updated. |
| 28 | .artifacts/cross-audit/ | SAFE | No inbound code or doc refs. The mulch cite (`harness.jsonl:12`) names `docs/audits/2026-10-01/opus48-cross-audit.md`, not this dir. |
| 29 | .planning/{ASK-LEDGER,CONTEXT-BUDGET-PLAN,HARNESS_DIRECTION,LIGHTWEIGHT-HARNESS-PLAN}.md | SAFE | Mentioned only in archived STATE-ARCHIVE text and each other. |
| 30 | .planning/STATE-ARCHIVE-2026-10-21.md | UNSAFE | `.planning/STATE.md:2` says "History: STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md". STATE.md is read at startup. The report's "0 inbound references" is wrong for this file. Update that line before moving. |
| 31 | docs/HOW_TO_CALL_BUILDERS.md | SAFE | Only `.planning/STATE-ARCHIVE.md:154` (history). |
| 32 | docs/plans/2026-09-30-model-router.md | UNSURE | `.mulch/expertise/routing.jsonl:9` ends "Details: docs/plans/2026-09-30-model-router.md" as prose. No code opens it. The pointer dangles after a move. |
| 33 | docs/plans/2026-10-03-context-diet.md | UNSURE | `.mulch/expertise/harness.jsonl:16` same pattern. Also cites `hook-impact` and `u7-memory-index` reports. |
| 34 | docs/audits/ (move to docs/archive/audits/) | UNSURE | No code opens the files, but about 30 citations would dangle. In-repo: `hooks/_hookout.py:14`, `_heredoc.py:9`, `_rmscan.py:11`, `irreversible-pause.py:9`, `route-only-gate.py:6`, `tests/test_irreversible_pause.py:3`, `agents/codex-audit.md:168`, `tools/route-model.sh:128` (U11 edits this file), `.mulch/expertise/harness.jsonl:12,14`. Outside: `free-model-router/data/route-eval-models.json` (about 15 `source` and `audit_rank_basis` strings), `data/models.json:67`. `free-model-router/tests/test_route_real.py:61` asserts the substring `awesome-harness/docs/audits/` in those strings. It checks the text only, so it still passes after a move, but the provenance breaks. |
| 35 | .artifacts/agent-reports old files (48 of 50) | SAFE | Only the destination dir is live: `agents/codex-audit.md` and `codex/hooks/subagent.py` write there, so keep the dir. |
| 36 | .artifacts/agent-reports/harness-slim.md | UNSAFE | `.northstar.md:25` cites it as evidence ("evidence: .artifacts/agent-reports/harness-slim.md"). `.northstar.md` is injected at session start. Keep it or fix the line. |
| 37 | .artifacts/agent-reports/hook-impact-2026-10-03.md | UNSURE | Cited in code comments only: `hooks/_rmsafe.py:11`, `scripts/merge_settings.py:74`, `hooks/retired/README.md:15` (and the live `~/.claude/hooks/_rmsafe.py:11`). Provenance, not behavior. Keep it or reword the comments. |
| 38 | .scratch/ (delete contents) | UNSURE | 39 files, none newer than Oct 1, 0 transcript reads. But `tools/finding.sh:2` cites `.scratch/design-subagent-ledger.md` as the ledger's design doc, and the directory name is a live convention (`agents/opus.md:61`, `BUILDER_STANDARD.md:21`, `codex/hooks/pre_tool_use.py:367`, `hooks/main-edit-guard.py:101`), recreated on demand. Save `design-subagent-ledger.md` first. `graphify-correct-usage.md` and `playbook-code-understanding.md` have 0 refs outside `.scratch`. |
| 39 | .findings/ | UNSAFE | Not a cache. `tools/finding.sh:2,10` is an append-only ledger ("never deletes"). `.findings/.current` points at the active session `2026-11-30-Rodrigos-MacBook-Pro-21337` (files written yesterday). `agents/codex-audit.md:28` and `agents/{codex,opus,gemini}.md` tell subagents to `finding.sh get <id>`. `.artifacts/agent-reports/u2-u3-subagent-audit.md` cites ids. |
| 40 | .codemap (delete) | UNSAFE | `tools/map-refresh.sh:99-106`: for this repo `l0.py` returns "DILUTED INDEX UNAVAILABLE", so the L0 row depends on a healthy `.codemap` and prints `L0 FAIL ... no healthy .codemap to serve this repo`. Regenerate with `python3 tools/codemap.py` instead of deleting. `map-refresh.sh --check` already shows `CODEMAP FAIL stale @2395355 vs HEAD`. |
| 41 | .pytest_cache, tests/__pycache__, tools/__pycache__ | SAFE | Ignored, 0 tracked. |
| 42 | .vscode/ | SAFE | Only a repowise MCP entry for VS Code. Project CLAUDE.md forbids repowise MCP, so nothing uses it. |
| 43 | .repowise/ (if deleted) | UNSAFE | `tools/chains/c5-dead.sh:19-20` exits 3 with "PREFLIGHT FAIL: no .repowise/ index". Also `tools/chains/c0-preflight.sh:35-40`, and c7-preship. The Unit C row's action is "rebuild graph", so keep it. |
| 44 | graphify-out/ (rebuild in place) | SAFE | Rebuild only. Deleting it would break orientation: `hooks/graphify-blindspot.py:50`, `tools/map-refresh.sh:121`, `codex/AGENTS.md`. |
| 45 | .artifacts/cloud-dispatch.log (gitignore) | SAFE | Written by `tools/dispatch-cloud.sh:97`. `git ls-files` does not list it, so a `.gitignore` line is enough. `tests/test_dispatch_cloud.sh:32,65` use it. |
| 46 | .artifacts/receipts/ (commit, do not delete) | SAFE | `tools/git-hooks/pre-commit:103` reads `.artifacts/receipts/$u.json`. Also `tools/verify-run.sh`, `tools/audit-prompt.sh`, `tests/test_verify_run.sh`. |

## Notes for the executor
- Before deleting any UNSAFE or UNSURE path, edit its citing file in the same commit. Never delete only the target.
- Fixes needed for the 7 UNSAFE paths:
  - #19: drop the claudemd-trim step in the harness-intel skill (repo and live copies).
  - #27: leave the file in place and gitignore it, or update `label_run.py:16`.
  - #30: update `.planning/STATE.md:2`.
  - #36: keep the report or change `.northstar.md:25`.
  - #39: do not touch.
  - #40: regenerate, don't delete.
  - #43: do not delete.
- HEAD moved to 6147ec6 while I worked (another session committed). A sibling report, `cleanup-verify-commit-safety.md`, is also untracked in `.artifacts/agent-reports/`.
- Transcript counts use 2494 files, excluding 8 audit sessions. A mention-only count would overstate use.
