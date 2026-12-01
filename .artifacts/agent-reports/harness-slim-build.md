# Unit C build evidence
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
