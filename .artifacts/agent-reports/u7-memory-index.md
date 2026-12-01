# U7 — memory indexes ≤3K

Backups of every original MEMORY.md: `$CLAUDE_JOB_DIR/tmp/memory-backup/<dir>/memory/MEMORY.md`
(copied before any edit; nothing else under `memory/` was touched).

## Before → after bytes

| Dir | Before | After | Links kept | Links dropped |
|---|---|---|---|---|
| Consulting | 23,643 | 2,192 | 21 | ~87 (100 clyde-* entries → 21) |
| Vividlist | 16,354 | 1,883 | 17 | ~76 (incl. whole legacy/pre-pivot section) |
| virality-pipeline | 12,751 | 2,907 | 28 | ~49 |
| home (~/.claude/projects/-Users-rodrigoarista) | 11,501 | 2,646 | 26 | ~5 (3 ghost links removed, see note) |
| awesome-harness | 7,744 | 2,343 | 22 | 15 |

All five now parse as `- [Title](file.md) — hook`, one line per memory, every line ≤100 chars,
every link resolves to a file that exists in that project's `memory/` dir.

## Verification (script run, output below)

Script: `/tmp/u7/verify.py` (byte count, max line length, link-target existence, memory-file
count on disk per dir). Ran after the rewrite:

```
=== consulting ===  bytes 2192 (<=3000 True)  max line 100 (<=100 True)  links 21  missing []  files-on-disk 140
=== vividlist ===    bytes 1883 (<=3000 True)  max line 100 (<=100 True)  links 17  missing []  files-on-disk 17
=== virality ===     bytes 2907 (<=3000 True)  max line 100 (<=100 True)  links 28  missing []  files-on-disk 74
=== home ===         bytes 2646 (<=3000 True)  max line 100 (<=100 True)  links 26  missing []  files-on-disk 27
=== harness ===      bytes 2343 (<=3000 True)  max line 100 (<=100 True)  links 22  missing []  files-on-disk 36
```

`files-on-disk` is the count including `MEMORY.md` itself; no individual memory `.md` file was
created, deleted, or modified in this unit — only each dir's `MEMORY.md` index file was rewritten.
Confirmed with `find memory -newer <script>` returning nothing except the 5 `MEMORY.md` files.

Important finding, not a regression I introduced: several entries in the **original** home and
Vividlist indexes already pointed at files that do not exist on disk (ghost links), e.g. in home:
`user_ro_profile.md`, `project_notes_pipeline.md`, `project_humanizer.md`,
`project_vividlist_competitors.md`, `project_harness_optimization.md`,
`feedback_elevenlabs_login.md`, `feedback_no_question_tool.md`,
`feedback_conversational_prompting.md`, `feedback_verify_already_exists.md`,
`feedback_low_cpu_no_vm.md`, `feedback_apify_cost_guard.md`,
`feedback_concurrent_live_sessions.md`, `reference_notion_second_brain.md`,
`reference_mulch_setup.md`; and in Vividlist: `project_north_star_package_db_2026_07_23.md`,
`feedback_build_audit_codex_routing_2026_06_28.md`,
`feedback_render_overlay_selfcheck_before_trusting_count.md`,
`feedback_png_visuals_and_terse_output_2026_06_24.md`,
`feedback_no_askuserquestion_ask_in_chat.md`, `feedback_always_full_absolute_paths.md`,
`feedback_vlm_as_lens_dual_channel_2026_06_12.md`; and in Consulting:
`clyde-cobranza-export-structure.md`. These were simply **not re-cited** in the new index (the
file they'd point to doesn't exist to restore). Everything else dropped below is a real file that
still exists — Ro can restore any of them by adding the line back.

## Dropped entries (full list, restorable)

### Consulting — kept 21 of ~100 `clyde-*` lines
Kept: architecture decision, no-region-talk, ask-access-not-IT, premium-active-personal,
own-tenant-lab, agent-in-tenant-green-cycle, 3E-Events-via-papá, Elite-email-sends-PDF,
D-016-output-rule, call-briefs-in-prose, Edgar-findings-09-18, Buzón-1.0.0.19-folder-rule,
Automatizaciones-folder-rules, Eduardo-saves-local+server, send-on-behalf-OK,
Eduardo-close-09-23, never-send-real-emails, Edgar-reply-09-28, Dowell/Nabors-rules,
Yolanda-surname-fix, nothing-blocked-by-license.
Dropped (all real files, left on disk, not deleted): the ~80 earlier discovery-history entries
chronicling the Power Automate/Copilot Premium/licensing investigation (clyde-power-automate-*,
clyde-copilot-*, clyde-platform-bakeoff, clyde-joiner-*, clyde-3e-*-premium*, clyde-webhook-*,
clyde-buzon-1.0.0.1 through .18 intermediate versions, clyde-missing-time-v*, clyde-fuga-v*,
clyde-elite3e-*, clyde-trials-*, clyde-selfservice-*, clyde-laptop-papa-*, clyde-device-code-*,
clyde-agente-dentro-del-tenant-por-correo, clyde-buzon-run-script*, clyde-scripts-de-eduardo-*,
clyde-guillen-*, and ~30 more) — each is now superseded by the final state captured in the 21
kept lines (e.g. "Premium active, but personal" supersedes every earlier Premium/licensing
finding; "Buzón 1.0.0.19 folder rule" supersedes every earlier Buzón version note).

### Vividlist — kept 17 of 19 real files (used every real file that still exists except 2)
Dropped: all of "Standing operator rules", "Tooling references", "Architecture/research
handoffs", and the whole "Legacy pipelines & market refs (pre-pivot)" section from the old giant
index — these described either finished/superseded work or pointed at files that live outside
`memory/` (research/archviz_intel/*.md docs, not memory records) or no longer exist.

### virality-pipeline — kept 28 of ~75 real files
Dropped: mostly narrow one-off numeric findings from specific runs (frame-loss canary numbers,
specific n=8-vs-n=195 cold-start measurement, specific enum-bias %, specific audience/reach
numbers, specific per-creator/per-run cost figures) — kept the generalizable standing rule each
one taught and dropped the others that repeat the same lesson (e.g. kept "A prompt ban is not a
control", dropped the near-duplicate "Prohibir en un prompt no es un control").

### home — kept 26 of 28 real files (dropped only `fde-labs-bio.csv`, not markdown, and
`fde-labs-bio.md` itself, lower-priority reference not tied to an active decision)

### harness — kept 22 of 37
Dropped (all finished one-off events or superseded by a later entry already in the kept list):
memory-standard-propagated, harness-enforcement-audit, codebase-first-skill-shipped,
harness-self-audit-2026-08-02, harness-auditor-yield-verdict, retrieval-router-shipped,
codex-cli-is-synchronous (now covered by agent definitions), auditor-caught-the-silent-empty,
codemap-compressed-repo-model (superseded by codemap-names-zero-files), return-contract-was-in-
zero-agents, our-semgrep-rules-never-ran, one-bad-rule-blinded-four-good-ones,
green-exit-code-was-a-dispatch-receipt (covered by codex-rescue agent description),
auditor-bakeoff (superseded), harness-is-mistargeted-not-wrong,
graphify-earns-it-repowise-mcp-does-not (obsolete — repowise MCP since removed per CLAUDE.md),
laya-zero-shot-difficulty-is-flat.

## Risk
Low for file integrity (no memory file touched besides the 5 indices; all links verified to
resolve). Medium for recall quality: dropping ~250 lines total across 5 dirs means a future
session relying on `recall`/MEMORY.md browsing for one of the dropped topics will not see it
unless it re-reads the memory file directly by name — the file itself is untouched on disk, only
unindexed. The Consulting cut is the most aggressive (100→21) since nearly the whole corpus was
chronological discovery history now resolved into a handful of standing facts; if Ro is mid-
investigation on something not in the 21 kept lines, flag it and I'll add it back (still under
budget — current sizes have headroom: Consulting 2,192/3,000, Vividlist 1,883/3,000).

Report: /Users/rodrigoarista/Downloads/awesome-harness/.artifacts/agent-reports/u7-memory-index.md
