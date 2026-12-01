# U6 / U8 / U9 text diet — 2026-10-03

Verdict: DONE (3 commits on context-diet, not pushed). Bytes saved ≈ 29.4K (U6 10,706; U9 7,071; U8 descriptions 11,597).
Commits: U6 d67b5e7 · U9 8dfde5e · U8 8873513.

## Before → after (bytes)
| File | Before | After |
|---|---|---|
| skills/awesomeharness/SKILL.md (+ live ~/.claude) | 7830 | 2479 |
| codex/skills/awesomeharness/SKILL.md (+ live ~/.codex) | 7841 | 2486 |
| ~/.claude/CLAUDE.md (= templates/global-CLAUDE.md) | 3704 | 3002 |
| .claude/CLAUDE.md (project; gitignored, live-only edit) | 2357 | 549 |
| codex/AGENTS.md (= ~/.codex/AGENTS.md) | 7055 | 2494 |
| docs/quality-gates.md (new, full gates verbatim) | 0 | 1865 |
| docs/claude-md-rationale.md (new, project CLAUDE.md history verbatim) | 0 | 2300 |

Global CLAUDE.md delegation section: 6 lines. Backup: $CLAUDE_JOB_DIR/tmp/CLAUDE.pre-U9.md (/Users/rodrigoarista/.claude/jobs/116ee60d/tmp/).

### U8 description bytes (frontmatter description only)
| File | Before | After |
|---|---|---|
| ~/.claude/skills/ast-mastering-hw | 362 | 147 |
| ~/.claude/skills/ast-reading | 370 | 145 |
| ~/.claude/skills/check-all | 298 | 135 |
| ~/.claude/skills/code-decompose | 684 | 139 |
| ~/.claude/skills/compact-prep | 165 | 115 |
| ~/.claude/skills/coursework-read | 364 | 154 |
| ~/.claude/skills/goal | 641 | 147 |
| ~/.claude/skills/harness-audit | 350 | 152 |
| ~/.claude/skills/harness-intel | 683 | 148 |
| ~/.claude/skills/harness-scout | 864 | 143 |
| ~/.claude/skills/humanizer | 341 | 151 |
| ~/.claude/skills/notes-inbox | 287 | 151 |
| ~/.claude/skills/orient | 580 | 148 |
| ~/.claude/skills/recall | 367 | 145 |
| ~/.claude/skills/state-trim | 309 | 148 |
| ~/.claude/skills/treg | 652 | 149 |
| ~/.claude/skills/ui-console-debug | 193 | 137 |
| ~/.claude/skills/youtube-research | 425 | 147 |
| ~/.codex/skills/pdf | 248 | 145 |
| ~/.codex/skills/treg | 652 | 149 |
| ~/.codex/skills/youtube-research | 371 | 147 |
| codex/skills/check-all (+live) | 356 | 145 |
| codex/skills/code-decompose (+live) | 486 | 138 |
| codex/skills/codebase-first (+live) | 240 | 138 |
| codex/skills/compact-prep (+live) | 317 | 151 |
| codex/skills/recall (+live) | 380 | 141 |
| agents/codex-audit.md (+live) | 1312 | 216 |
| agents/codex.md (+live) | 915 | 245 |
| agents/gemini.md (+live) | 1234 | 229 |
| agents/map-refresh.md (+live) | 1180 | 230 |
| agents/opus.md (+live) | 879 | 233 |
| **total** | 16505 | 4908 |

Old description text moved verbatim to the end of each body under "## Former description (moved from frontmatter, context diet U8)" (agent <example> blocks included). Backups of live files: /Users/rodrigoarista/.claude/jobs/116ee60d/tmp/u8bak/.
Out of repo, also edited live-only: ~/.claude/skills/{ast-mastering-hw,ast-reading,coursework-read,harness-audit,harness-scout,humanizer,recall,state-trim,treg}, ~/.codex/skills/{pdf,treg,youtube-research}. Not tracked anywhere; a vendor update (treg, pdf) may overwrite.

## Rule-preservation checklist (rule → one home)
| Rule | Lives in |
|---|---|
| Main orchestrates, does not build; main edits only orientation files + tiny harness tweaks | global CLAUDE.md Delegation 1; AGENTS.md Delegation 4 |
| Router decides builder/auditor/model/effort: `~/.claude/tools/route-model.sh "<task>"` (fmr route), DO-NOT-LAUNCH, `fmr status` | global CLAUDE.md Delegation 2; Codex: AGENTS.md (`~/.codex/tools/route-model.sh`) |
| Record `fmr outcome <id> pass|pass_with_fixes|reject|reworked|abandoned` (full command) | global CLAUDE.md Delegation 2; AGENTS.md (+ sandbox: rerun escalated) |
| Spend rules; never Codex reset credits without Ro's yes; Ro naming a model wins | global CLAUDE.md Delegation 3; AGENTS.md Delegation 3 |
| Audits always cross-family + auditor mapping, shared rubric | global CLAUDE.md Delegation 4; AGENTS.md Delegation 2 (skills step 4 now points to Delegation) |
| Agent types claude/codex; never general-purpose (no gate claimed; spawn-gate retired) | global CLAUDE.md Delegation 5 |
| Councils: one Codex + one Claude (Gemini optional) | global CLAUDE.md Delegation 6 |
| Codex: Codex models as native subagents, Claude via `claude -p --model`; don't emulate Claude agent types; one builder, wait, distinct auditor, never skip | AGENTS.md Delegation 1-2,4 |
| REUSE/ADAPT/REJECT + STOP; ponytail ladder | skills step 1 (ladder text: global CLAUDE.md Ponytail / AGENTS.md Ponytail) |
| Spec CONTEXT/REUSE/CHANGE/GOAL/VERIFY with GOAL/VERIFY definitions | skills step 2 |
| One builder per unit; no concurrent siblings in dirty checkout | skills step 3 |
| Verdict rubric (severity + REJECT/PASS WITH FIXES/PASS) | skills step 4, byte-identical to HEAD (diffed) |
| Re-audit until not REJECT, fix every item, verify agent reports | skills step 4 |
| Check + commit scoped + ml record + .now.md/STATE + push | skills step 5 |
| After a handoff use /compact-prep then /clear | skills (Codex: $compact-prep then /clear) |
| Sub-agent report file + ≤8-line return, no raw logs | skills Sub-agents / Agents |
| 200-line cap, 300 pre-existing ceiling, ratchet bypass only with Ro's yes | skills Non-negotiables (once; step-2 duplicate removed) |
| Preserve dirty work; no unauthorized spend/prod/messages/destructive | skills Non-negotiables |
| Quality gates | skills (5 lines) + full text docs/quality-gates.md; global CLAUDE.md pointer |
| Message discipline, compaction-safe close, pending.md outlet | global CLAUDE.md; Codex: AGENTS.md Rules |
| Main session stays on Anthropic | global CLAUDE.md Models (removed from skill) |
| Graphify; repowise CLI only (c5/c7), no MCP; c0-preflight first; claude-api denied | global CLAUDE.md Graphify; project .claude/CLAUDE.md |
| Memory ≤2 sentences, STATE trimmed/archived; never rewrite northstar objective | AGENTS.md Rules |
| Hook inventory | dropped (hooks speak when they fire; list in settings.json + hooks/retired/README.md) |

Rule-uniqueness grep (claude set = global + project CLAUDE.md + skill; codex set = AGENTS.md + codex skill): "200 lines" 1/1, "cross-family" 1/1, "reset credits" 1/1.

Words cut, flagged: ponytail plugin's AGENTS.md block compressed to 4 lines (all rules kept incl. edge-case-correct, accessibility, hardware calibration); "No subagents → build then self-audit" kept in Codex skill; awesomeharness "re-invoke reloads by design" and pre-commit "runs check-all --fast" were descriptions, not rules — dropped.

## U8: skills with 0 uses in 30 days (NOT deleted — for Ro)
Method: 11,173 transcripts under ~/.claude/projects modified in last 30d, counting Skill tool calls + typed <command-name> slash commands (file-mtime filter, so counts may over-include; zeros are true zeros for Claude). Codex usage not scanned.
0 uses: check-all, code-decompose, coursework-read, goal, harness-audit, harness-scout, notes-inbox, orient, recall, state-trim, treg, ui-console-debug.
Used: awesomeharness 359, compact-prep 197, ast-mastering-hw 5, ast-reading 5, harness-intel 4, humanizer 2, youtube-research 1.

## Verification
- tools/skill-drift.sh: "18 copies in sync" (now also mirrors templates/global-CLAUDE.md and codex/AGENTS.md); false branch tested: extra line → DRIFT exit 1, missing → MISSING exit 1.
- tools/desc-bytes.py (new): "0 over cap" across ~/.claude/skills, ~/.codex/skills, repo skills/, codex/skills/, ~/.claude/agents, agents/.
- YAML safe_load on every touched frontmatter: OK. Found + fixed my own unquoted ': ' in the Codex awesomeharness description. Pre-existing: agents/opus48-audit.md fails strict YAML (unchanged; Claude Code still loads it).
- `claude -p` agent listing: codex, codex-audit, gemini, map-refresh, opus, opus48-audit, claude all present.
- Session reminders already show the new skill descriptions live.

## Risks
- Codex awesomeharness / AGENTS.md wording is compressed; Codex routing quality on shorter skill descriptions is untested.
- Project .claude/CLAUDE.md is gitignored: its change exists only on this machine.
- Live-only skill edits (treg, pdf, etc.) can be overwritten by vendor updates.

## Audit REJECT fix — restored rules
(Audit file `.artifacts/agent-reports/u6-u8-u9-audit.md` was not on disk; fixed from the coordinator's 7-item list.)
| # | Rule restored | Where | Bytes after |
|---|---|---|---|
| 1 | Don't use `general-purpose` or `Explore` agents (no gate claim) | global CLAUDE.md Delegation 5 (+ templates mirror) | 3015 |
| 2 | Agent reports are claims: independently check the tree and command output | both awesomeharness, step 4 | 2625 / 2632 |
| 3 | Every touched file ≤200 lines (all files, in spec step) | both awesomeharness, step 2 | (same) |
| 4 | Load specs/skills/MCPs only when the task needs them | both awesomeharness, Tools line | (same) |
| 5 | `.northstar.md` updated at close alongside `.now.md` + STATE | codex/AGENTS.md Rules (+ ~/.codex) | 2541 |
| 6 | graphify only when `graphify-out/graph.json` exists | codex/AGENTS.md Rules | (same) |
| 7 | orient scope: before code, re-proposing, new feature/module/schema/dep, refactor, joining subsystems, skip trivial (159 B); recall scope incl. "at the start of substantive work" + before proposing (Claude live 154 B, codex 153 B) | skills/orient, ~/.claude/skills/recall, codex/skills/recall | — |
All within the +10% cap (≤2,750). Note: "200" now appears twice in the skill (step 2 = every touched file; Non-negotiables = source-file cap + 300 ceiling); different scopes, both pre-existing.
Verification: skill-drift 18 in sync; desc-bytes 0 over cap; YAML ok; live copies reinstalled.
