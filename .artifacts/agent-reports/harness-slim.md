# Unit C — lighter awesomeharness and recurring prune check

Implementation and deterministic verification complete; strict cross-family audit remains blocked.
No commit, push, global installation or other-repo edits were performed.

## Decisions and reuse evidence
ADAPT: tools/state-distiller.py:68-97 already owns archival planning/apply; original CLI at 130-148 is fail-safe. Added --budget there, no new scanner CLI or dependency.
REJECT: tools/check-all/claudemd_drift.py:222-258 checks stale path/npm references, not size budgets; its nonzero drift contract differs and the file already exceeds 200 lines.
REUSE: tools/check-all/check_all.sh:40-55 reads base_command/max_file_lines; template now matches it. GATE: BUILD; bounded contract and FILE PLAN: harness-slim-spec.md.
Recall: ml search instruction budget returned no records. Graphify confirmed the distiller CLI/function seam.
No new durable mulch record: this unit's convention and evidence already live in its skill, CLI, runnable regression and reports; avoid a duplicate memory entry.

## Independent verification and preserved work
Main reran old + budget selftests and final normalized skill comparison; both source copies differ only in / versus $ invocation tokens.
Main ran check-all on the actual checkout: exit 0, OVERALL READY. Advisory issues are listed below, not treated as clean scans.
Main inspected positive/negative template check output, diff, global-rule retention, and checksums of pre-existing dirty code/config/hook files; all recorded unrelated hashes matched at that check. A final recheck later detected concurrent changes in templates/settings.json and hooks/agent_gate_selftest.py; Unit C issued no writes to either and left their current contents untouched.
STATE is 12 lines; original 248 lines preserved exactly by concatenating STATE-ARCHIVE.md (161 lines) and STATE-ARCHIVE-2026-10-21.md (87 lines). Original Unit B .now.md handoff is also preserved in harness-slim-spec.md.
All Unit C files stay <=200 lines; largest touched source is state-distiller.py at 198 lines. Existing unrelated oversized sources remain unchanged.
.now.md and STATE give the exact resume point; .northstar.md objective is unchanged, with a Unit C progress note appended.

## Strict gate and remaining actions
Required cross-family auditor: claude-opus-5-5 medium, from route receipt 6f0a0ba8. Real CLI audit attempt exited 1: Not logged in · Please run /login.
No Claude review ran; harness-slim-audit.md records VERDICT: REJECT for the missing required audit. Main review does not substitute for it.
Router outcome: abandoned because the full builder/auditor route could not finish; implementation is retained for audit.
Live skill-drift necessarily reports the two changed installed awesomeharness copies; source parity and isolated mirror checks pass. User forbids live installation in this unit, so no live files were modified to hide drift.
Prune output is advisory/read-only. Findings outside this unit's planned files remain proposals; global CLAUDE rewrite is global-claudemd-proposed.md only. Optional .harness overrides omitted to keep the extension small.
STATE --apply still uses its existing 12k-token threshold and keeps the last section; budget output explicitly warns to archive smaller long STATE files manually. This unit manually preserved the correct current scope rather than trusting section ordering.
Next: authenticate Claude, run the final-tree cross-family audit, resolve findings, stage only Unit C files plus .now.md, then have the orchestrator apply the proposed global text and install source skills. No commit requested.

## Builder evidence and pasted verification output
REUSE/ADAPT/REJECT and FILE PLAN: [harness-slim-spec.md](harness-slim-spec.md).

## Changes
- Added read-only --budget mode to tools/state-distiller.py; existing distill behavior stays intact.
- Recursively checks instruction bytes, STATE/.now line counts, plus all three global files. Skips dependencies/VCS/generated trees and directory symlinks. Canonical paths deduplicate global files when scanning HOME. Missing roots/unreadable or broken repo files report BUDGET ERROR; never falsely print clean.
- --budget takes precedence over --apply and writes nothing. Always exits 0; clean output is PRUNE: none.
- Both awesomeharness skills: 2125 bytes; only / versus $ invocation tokens differ. Quality gate detail remains mandatory through docs/quality-gates.md. Hook-enforced rules are omitted, delegation remains linked.
- Step 0 uses canonical repository tool path because install.sh --codex does not install state-distiller.py (install.sh:51-54); normal Claude installation copies all tools (install.sh:80).
- Template now uses base_command and max_file_lines=200, matching check_all.sh:40-55; README documents these keys.
- Global CLAUDE proposal: 2189 bytes, all live rules retained. No global files changed.
- Optional .harness overrides omitted. STATE remedy names --apply and explicitly warns of existing 12k-token threshold; smaller long STATE files need manual archival.

## Runnable verification
`python3 tools/state-budget-selftest.py`:
```
budget selftest passed: boundaries, recursion, globals, symlinks, errors, read-only
```
Tests cover exact byte/line boundaries, nested hidden instruction directories, ignored dependencies/VCS, no directory-symlink traversal, each global file, HOME deduplication, missing root/broken file, no writes even with --apply, and PRUNE: none.
`python3 tools/state-distiller.py --selftest`: selftest passed (existing archival behavior).
Mutation: temp copy changed byte limit 2500 -> 2501; selftest failed as expected on missing PRUNE output. No source mutation remains.
Normalized source-copy comparison passed. `wc -c skills/*/SKILL.md`:
```
2125 skills/awesomeharness/SKILL.md
11152 skills/code-decompose/SKILL.md
2786 skills/compact-prep/SKILL.md
8146 skills/harness-intel/SKILL.md
4880 skills/youtube-research/SKILL.md
```
Codex awesomeharness: 2125 bytes. Touched sources <=200 lines: state-distiller 198, selftest 70, README 182, skills 19 each, template 5.

## Budget output: repository root
`python3 tools/state-distiller.py . --budget` (exit 0):
```
PRUNE: /Users/rodrigoarista/.claude/CLAUDE.md 3015 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/.claude/skills/awesomeharness/SKILL.md 3477 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/.codex/AGENTS.md 2583 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/codex/AGENTS.md 2583 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/codex/skills/code-decompose/SKILL.md 6285 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/codex/skills/compact-prep/SKILL.md 3639 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/skills/code-decompose/SKILL.md 11152 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/skills/compact-prep/SKILL.md 2786 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/skills/harness-intel/SKILL.md 8146 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/awesome-harness/skills/youtube-research/SKILL.md 4880 bytes > 2500 → move detail to docs/, keep pointers
```

## Budget output: another repository
`python3 tools/state-distiller.py ~/Downloads/Consulting --budget` (exit 0):
```
PRUNE: /Users/rodrigoarista/.claude/CLAUDE.md 3015 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/.claude/skills/awesomeharness/SKILL.md 3477 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/.codex/AGENTS.md 2583 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.agents/skills/clyde-pdf/SKILL.md 6039 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.agents/skills/dossier-sistema/SKILL.md 4943 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.agents/skills/fabricar-flow/SKILL.md 6036 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.agents/skills/meeting-analysis/SKILL.md 7621 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.claude/skills/clyde-pdf/SKILL.md 4930 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.claude/skills/dossier-sistema/SKILL.md 3942 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.claude/skills/fabricar-flow/SKILL.md 5041 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/.claude/skills/meeting-analysis/SKILL.md 11109 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/CLAUDE.md 6835 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/Clyde&Co-Garzatello/CLAUDE.md 9233 bytes > 2500 → move detail to docs/, keep pointers
PRUNE: /Users/rodrigoarista/Downloads/Consulting/Clyde&Co-Litigio/CLAUDE.md 3584 bytes > 2500 → move detail to docs/, keep pointers
```
Other repo/global findings are proposals only, not edited. Other existing oversized skills remain outside this unit's planned files.

## Template execution proof
Copied JSON template to a temp repo as .check-all.json; changed only base_command.
- `touch base-command-ran`: base-gate PASS rc=0, marker present, OVERALL READY exit 0.
- `exit 7`: base-gate FAIL rc=7, OVERALL NOT READY exit 1.
Both ran actual tools/check-all/check_all.sh. Output retained during session at /tmp/unit-c-template.txt. Optional Semgrep failed certificate trust initialization; advisory only. Existing best-effort global stamp write blocked by sandbox.

## Drift and repository gate
`bash tools/skill-drift.sh` exit 1:
```
DRIFT claude awesomeharness: 51 lines differ
DRIFT codex awesomeharness: 50 lines differ
```
This compares source to installed files; user forbids global installation. All other copies matched. Isolated source-mirror directories with CLAUDE_SKILLS_DIR/CODEX_SKILLS_DIR and awesomeharness filter: `skill-drift: 2 copies in sync` exit 0. Normalized source equality separately passed.
`bash tools/check-all/check_all.sh .` exit 0, OVERALL READY; real configured base command passed. Advisory warnings: 19 existing oversized files, existing TODOs, Semgrep certificate trust failure (unscanned count unknown). Stamp log write blocked by sandbox EPERM. Full session output: /tmp/unit-c-check-all.txt.

## Pending
Independent cross-family audit and main-owned orientation/staging/report. No commit or staging performed by builder. Unrelated dirty files left untouched.

## Scoped staging result
Attempted git add with an explicit Unit C file list plus .now.md; exit 128:
```
fatal: Unable to create '/Users/rodrigoarista/Downloads/awesome-harness/.git/index.lock': Operation not permitted
```
The sandbox disallows .git writes and approval is unavailable. Nothing is staged; no workaround or commit attempted.
Stage the edited/new files named in harness-slim-spec.md, including both STATE archives, all four harness-slim reports/spec, global proposal and .now.md. Preserve the unrelated .check-all.json, COMPACT_HANDOFF.md, hook/settings/merge work and other existing reports.

Final concurrency note: templates/settings.json and hooks/agent_gate_selftest.py changed after the earlier all-matching checksum check. The other four recorded unrelated hashes still match. No restore/reset was attempted; review other-lane work separately.

After detecting concurrent Unit B changes, main reran actual repo check-all once: exit 0, OVERALL READY. Final session log: /tmp/unit-c-check-all-final.txt; same advisory/environment limits remain.

## Unit C fix

Restored all HIGH instruction omissions, rejected budget/write-mode conflicts before dispatch, added both mixed-argument regressions, and copied the 2,286-byte global mirror exactly. No commits or installations.

REUSE/ADAPT: skill opening and existing loop; state-distiller main argument dispatch; budget selftest fixtures and subprocess pattern. Gate: BUILD. File plan: the five named CHANGE files only; skills <=2200 bytes and Python files <=200 lines. This report is append-only.

```text
$ wc -c skills/awesomeharness/SKILL.md codex/skills/awesomeharness/SKILL.md
    2198 skills/awesomeharness/SKILL.md
    2198 codex/skills/awesomeharness/SKILL.md
    4396 total
```

```text
$ diff skills/awesomeharness/SKILL.md codex/skills/awesomeharness/SKILL.md
3c3
< description: Ro's coding loop. Use on /awesomeharness or any build, refactor, audit.
---
> description: Ro's coding loop. Use on $awesomeharness or any build, refactor, audit.
14c14
< 5. Unit + repo check-all, real output. Commit scoped; ml record; .now.md (NOW/LAST_VERIFIED/NEXT <=5 lines), STATE resume; push. Handoff: /compact-prep then /clear.
---
> 5. Unit + repo check-all, real output. Commit scoped; ml record; .now.md (NOW/LAST_VERIFIED/NEXT <=5 lines), STATE resume; push. Handoff: $compact-prep then /clear.
```

```text
$ ls .planning/STATE-ARCHIVE.md 2>/dev/null; python3 tools/state-distiller.py . --selftest --budget; echo rc=$?
.planning/STATE-ARCHIVE.md
usage: --budget cannot be combined with --selftest or --apply
rc=2
```

```text
$ python3 tools/state-distiller.py --selftest --budget; echo rc=$?
usage: --budget cannot be combined with --selftest or --apply
rc=2
```

```text
$ python3 tools/state-distiller.py --selftest; echo rc=$?
selftest passed
rc=0
```

```text
$ python3 tools/state-budget-selftest.py
budget selftest passed: boundaries, recursion, globals, symlinks, errors, read-only
```

```text
$ cmp templates/global-CLAUDE.md ~/.claude/CLAUDE.md; echo rc=$?
rc=0
```

```text
$ wc -l tools/state-distiller.py tools/state-budget-selftest.py
     200 tools/state-distiller.py
      80 tools/state-budget-selftest.py
     280 total
```

Protected-file SHA-256 comparison: PASS; .northstar.md, .now.md and every existing .planning/ file unchanged. STATE-ARCHIVE.md existed before this fix, so the ls output reflects the baseline; isolated mixed-argument tests prove no archive creation and unchanged sample bytes.

Root independently reviewed the final guard, restored instructions, mirror parity and regression assertions. All requested VERIFY results pass (diff exit 1 is expected for the two invocation lines). Cross-family audit unavailable: routed claude-opus-5-5 launch returned "Not logged in · Please run /login" (exit 1); no independent audit PASS claimed. Broader check-all was not run because this unit restricts writes to its named files; its hook suite and stamp can write outside that list. User scope overrides compact-prep commits, memory, metadata and push.
