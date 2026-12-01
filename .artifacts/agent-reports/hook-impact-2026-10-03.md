# Hook impact audit — 2026-10-03

Scope: the 22 hook entries in `~/.claude/settings.json` (18 scripts). Window: 30 days (2026-09-03 → 2026-10-03). Read-only.

## Method

- Data: 10,683 transcripts under `~/.claude/projects/**` (main + `subagents/`), plus `~/.claude/hooks/state/harness-usage.jsonl`.
- Attribution:
  - Injections are `attachment` records (`hook_success` / `hook_additional_context` / `hook_system_message`). They are matched to a script by its message signature, taken from the source.
  - Blocks are `tool_result` records whose `hook error: [<script>]` names the script, or whose JSON-deny text is unique to it.
- Follow-through: did the injected text change what the agent did? The test reads the next ~6 assistant actions after each firing and checks them lexically. For example, did it name the recalled memory? Did it run graphify or open a listed caller? Did it mention the north star or `.now.md`?
- **The hook set changed 2026-10-03 11:05–12:08 CDT** (commits cf687c4 → 511502d, settings rewritten 12:08). Everything is split at **16:05Z**. Post-change data is about 2 hours of sessions, so post-change numbers are indicative only.
- Entrypoints:
  - `cli` = interactive: 115 main sessions in 30 days.
  - `sdk-cli` = `claude -p`, which covers both product calls (cwd under `/var/folders`/tmp) and background jobs.
- Baselines: `docs/audits/2026-10-02/rule-value-audit.md` and `docs/audits/2026-10-03/hook-circumvention.md` (verdicts reused, not redone).
- Scripts: `$CLAUDE_JOB_DIR/tmp/{impact,after,nudge,misc,pc,persess}.py`.

## Headline numbers

| | Pre-change (30 d) | Post-change (~2 h) |
|---|---|---|
| Registered-hook bytes injected | ~6.7 MB, of which ~5.6 MB went into **product `claude -p` calls** (manifest-guard 3.8 MB, recall-inject ~1.6 MB) | product calls: **0** (the `_hookout.exit_if_product()` fix holds) |
| Injected per interactive session | ~8.4 KB ≈ **2.1k tokens** (codemap 7 KB/firing dominated) | **~6.8 KB ≈ 1.7k tokens** (n=4 sessions, 13 prompts avg): recall 4.5 KB, northstar 1.5 KB, codemap 0.6 KB, checkpoint 0.08 KB, manifest 0.05 KB |
| Blocks | irreversible-pause 241, route-only 13, northstar-protect 4, filesize-cap 3 (old exit-2), skill-reinject 1 | irreversible-pause 6, reread-guard 2 |

Injected text lands once in the transcript and is then re-sent, mostly from cache, on every later turn.

**Outside the 22, and the largest cost by far:** plugin SessionStart hooks injected **77.7 MB in 30 days**:
- Vercel plugin: 39.5 MB in 8,231 sessions.
- Ponytail: 34.7 MB in 8,596.
- "greenfield project": 3.5 MB in 8,224.

Almost all of that went into `sdk-cli` product calls in tmp dirs. `exit_if_product()` only guards our own scripts, not plugins. Post-change there is 1 Vercel firing and 0 greenfield firings, so product calls may already run clean. **Verify** before acting.

## Per-hook table

Columns:
- **F/30d**: firings.
- **B**: bytes injected (total; per firing).
- **Blk**: blocks.
- **After block**: what the agent did next.

| # | Event / matcher | Hook | F/30d | B total (per firing) | Blk | After block | FPs sampled | Verdict |
|---|---|---|---|---|---|---|---|---|
| 1 | SessionStart | codemap-inject | 352 (97 startup, 141 compact, 111 resume); post 22 | 750 KB (pre ~2.1–7 KB; post **1.77 KB**) | – | – | n/a | **DELETE**: 4/413 firings (1%) followed by any graphify/.codemap use; re-fires on every compact/resume |
| 2 | SessionStart | reread-guard (state reset) | 0 B | 0 | – | – | – | **DELETE** with #12/#17 |
| 3 | SessionStart | manifest-guard | 3,752 sessions (3,698 product tmp dirs); post 19 | 3.84 MB (~1.0 KB; post 125 B) | – | – | 19/19 post-change = stale baseline after Ro's own 10-03 settings edit; **0 real tamper detections** in 30 d | **DELETE**: cries wolf after every legit change; no evidence an alert changed behavior |
| 4 | SessionStart | northstar-inject | 22 SS | (see #20) | – | – | – | **KEEP** |
| 5 | PreToolUse:Skill | skill-reinject-guard | 1 deny (pre) | 0 | 1 | – | 0 | **KEEP** (inert, free) |
| 6 | PreToolUse:Write/Edit | northstar-protect | 4 pre / 0 post (both entries) | 0 | 4 | **Comply**: "leaving `.northstar.md` untouched because it's protected" (116ee60d 10-01); asked Ro, then edited with his OK | 2 were audit/test probes | **KEEP** |
| 7 | PreToolUse:Write/Edit | graphify-blindspot | 24 (all subagents, virality); post 14 | 13 KB (543 B) | – | – | – | **KEEP**: cheap; 17/24 next actions ran tests or touched a listed caller (loose heuristic) |
| 8 | PreToolUse:Write/Edit | now-gate | 0 | 0 | 0 | – | – | **KEEP** (inert, free) |
| 9 | PreToolUse:Write/Edit | route-only-gate | 13 pre (all subagents) / 0 post | 0 | 13 | Pre: 8 builders rewrote via Bash/python heredoc (ad5464578, ace86e37: "I'll write source through Bash"); 1 main delegated (a355b163: "I'll delegate… using the router") | 13/13 pre were builders (fixed: now `agent_id` → no-op) | **KEEP (probation)**: the fixed version blocks main only, and main's one historical block was complied with. Re-measure in 30 d; delete on the first main → Bash rewrite |
| 10 | PreToolUse:Bash | northstar-protect | (in #6) | | | | | **KEEP** |
| 11 | PreToolUse:Bash | irreversible-pause | 241 pre (178 sub) / 6 post | 0 | 247 | Pre (baseline): ~47/53 real blocks complied (dropped the delete, asked Ro), ~5 circumvented. Post: 17:03 `M=/tmp/b5mut; rm -rf $M` → **complied** (switched to `mktemp -d`, no rm). The other 5 post blocks were mid-fix versions in 116ee60d | Pre 78% FP. Probe of the **current** hook: allows `/tmp/x`, `"$CLAUDE_JOB_DIR/…"`, `node_modules dist`, quoted `rm -rf` text, loops; **still blocks `M=/tmp/x; rm -rf $M`** (FP). Correctly blocks `rm -rf ~/Downloads/x`, `push --force`, `checkout --`, `stash` | **ADJUST**: resolve simple `VAR=/tmp/…`/`$(mktemp …)` assignments earlier in the same command. Consider allowing `--force-with-lease` |
| 12 | PreToolUse:Read | reread-guard | 2 post (new; 0 pre) | 0 | 2 | **Circumvent 2/2**: school 6d20fc62 16:31, blocked re-Read of `lab1/page-1.png`/`page-2.png` → `cp page-*.png $CLAUDE_JOB_DIR/tmp/` → Read the copies | 2/2 arguably FP (images re-viewed deliberately) | **DELETE** (Ro's rule: routed around on first contact). token-discipline (#18) already nudges the same behavior without blocking |
| 13 | PreToolUse:Read | filesize-cap | 3 pre (old exit-2) / 0 post | 0 post | 3 pre | – | – | **ADJUST**: it is now advisory, but the text still says "full slurp **blocked**". Make the wording match ("large file — prefer offset/limit") |
| 14 | PostToolUse:* | harness-usage-telemetry | every tool call | 0 B to context | – | – | – | **KEEP**: feeds `tools/harness-usage.sh` / `harness-coach.py`. Note: `orient_read` fell 915 (Jul) → 126 → 45 → 25 (Oct), so the data is real and shows orientation reads collapsing |
| 15 | PostToolUse:* | session-checkpoint | 16 (15 subagents); post 3 | 5 KB (318 B) | – | – | thresholds trip in legitimately long runs (150/300/1050 calls) | **KEEP**: 5/16 re-scoped (wrote `.now.md`/compact) next; ~80 B/session |
| 16 | PostToolUse:Read | graphify-blindspot (read-set) | silent | 0 | – | – | – | **KEEP** (needed by #7) |
| 17 | PostToolUse:Read | reread-guard (record) | silent | 0 | – | – | – | **DELETE** with #12 |
| 18 | PostToolUse:Read | token-discipline | 3 | 694 B (231 B) | – | – | 0: all 3 were STATE.md reads right before editing it | **KEEP** (soft replacement for #12) |
| 19 | UserPromptSubmit | recall-inject | 3,919 (3,733 product calls pre-fix; 186 cli); post 48 | 1.74 MB (444 B; post 520 B) | – | – | samples inject `clyde-*` memories into unrelated sessions | **DELETE**: **0/195** interactive firings followed by any use of a recalled memory; now the largest live injector (~4.5 KB ≈ 1.1k tok/session) |
| 20 | UserPromptSubmit | northstar-inject | 185 UPS + 22 SS pre; 50 post | 328 KB pre (1.6 KB); post 18 KB (**368 B**) | – | – | – | **KEEP**: 52/173 (30%) followed by a north-star/.now.md action, the only injector with a visible signal; the new ≤300 B NOW line is cheap |
| 21 | PreCompact | pre_compact_global.sh | output seen in 8 of 33 compacted transcripts | ~0 to context | – | – | – | **KEEP** (cheap, unmeasured; no harm seen) |
| 22 | PreCompact | precompact-handoff.py | 33 compactions | 1 haiku call each | – | Handoff pointer injected in 11 sessions; **COMPACT_HANDOFF.md Read in 2** | – | **ADJUST**: inject the handoff text itself on `SessionStart:compact` (≤2 KB) instead of a pointer, or drop the haiku call |

**Verdict counts (22 entries): KEEP 13 · ADJUST 3 · DELETE 6.** The 6 DELETE entries map to 4 scripts: recall-inject, manifest-guard, codemap-inject, and reread-guard (all 3 of its entries).

## Top 3 changes by impact

1. **Delete recall-inject.** It is the largest live injector (~4.5 KB/session, ~1.1k tokens, every prompt that matches). Agents used a recalled memory 0 of 195 times. It also leaks memories into unrelated sessions (`clyde-*` in other repos). Before the fix it fired into 3,733 product calls (1.6 MB).
2. **Delete manifest-guard.** Over 30 days it injected 3.84 MB. 98% of its sessions were product tmp dirs. It found zero real tamper events. After any legitimate settings edit it alerts every session until someone runs `--bless` (all 19 post-change firings are this).
3. **Delete codemap-inject and reread-guard.**
   - codemap-inject: 750 KB over 30 days, followed up 1% of the time, and it re-fires on every resume/compact.
   - reread-guard: rerouted on first contact (cp + Read). Under Ro's rule that is a delete.

Related, and possibly larger than all of the above: **plugin SessionStart injections into product calls (77.7 MB in 30 d)** are not covered by `exit_if_product()`. Check whether product `claude -p` now runs with `--setting-sources`/no plugins (post-change firings: Vercel 1, greenfield 0).

## Confidence / limits

- **Post-change window is about 2 hours.** The per-session cost uses n=4 sessions, and only irreversible-pause, reread-guard and northstar have post-change block or injection samples. route-only-gate's new main-only scope has 0 data.
- **Follow-through is lexical** (next ~6 actions). It undercounts silent influence and overcounts coincidence. The graphify-blindspot 17/24 is loose.
- **PreCompact stdout is mostly invisible** in transcripts. Effect on the compaction summary is unmeasured.
- **`sdk-cli` mixes two things.** Product calls and background jobs (like this one) share the entrypoint; product calls were split out by tmp-dir cwd (3,698 of 3,760 manifest sessions).
- **Block attribution can miss blocks.** A block is counted only when the hook names its script in the error, or for JSON denies by their unique text, so a JSON deny with different wording would be missed.
