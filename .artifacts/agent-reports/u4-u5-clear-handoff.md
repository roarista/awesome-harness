# U4 + U5 builder report: /clear handoff, compact-prep <=3K (2026-10-03)

## Verdict
PASS on every VERIFY item in docs/plans/2026-10-03-context-diet.md (U4, U5). One open action for Ro: re-bless manifest-guard.

## Changes
- NEW `hooks/clear-resume.py` (66 lines). SessionStart, source `clear` only. Injects `<root>/.planning/CONTINUE.md` if <48 h old (cap 1,500 B), else the first 5 lines of `.now.md`, else nothing. Root = walk up from payload cwd to the first dir with `.git` or `.planning`. Product calls exit silently (`_hookout.exit_if_product()` first). Uses `_hookout.inject`.
- `scripts/merge_settings.py` (143 -> 145 lines): `("clear", python3 "$HOME/.claude/hooks/clear-resume.py")` under SessionStart.
- NEW `tests/test_clear_resume.py` (74 lines, Python only): fresh CONTINUE, stale (49 h) falls back to .now.md, .now.md fallback capped at 5 lines, non-clear sources (startup/resume/compact) silent, nothing-to-inject silent.
- `skills/compact-prep/SKILL.md` 17,505 -> 2,527 B. Keeps MINIMUM PATH (every command), AT-RISK check, CONTINUE template (written to `.planning/CONTINUE.md`), and "Now `/clear` (use `/compact` only mid-task)".
- NEW `docs/compact-prep-why.md`: the old protocol text after MINIMUM PATH, moved verbatim with a 4-line header.
- `codex/skills/compact-prep/SKILL.md` NOT touched (separate 3.4K Codex copy; Codex has no /clear hook; out of scope).

## VERIFY outputs (verbatim)
`python3 tests/test_clear_resume.py`
```
test_clear_with_fresh_continue (__main__.T) ... ok
test_non_clear_source_is_silent (__main__.T) ... ok
test_nothing_to_inject_is_silent (__main__.T) ... ok
test_now_fallback_when_no_continue (__main__.T) ... ok
test_stale_continue_falls_back_to_now (__main__.T) ... ok
Ran 5 tests in 0.167s
OK
```
Same suite against the live copy (`HOOKS_DIR=~/.claude/hooks`): OK. `cmp` repo vs live hook: identical.

Direct run, `CLAUDE_CODE_ENTRYPOINT=cli python3 hooks/clear-resume.py <<< '{"source":"clear","cwd":"<tmp>"}'`
```
{"suppressOutput": true, "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": "Resumed after /clear. Handoff from .planning/CONTINUE.md:\n=== CONTINUE ===\nNEXT: demo\n==="}}
```
Same input as a product call (`CLAUDE_CODE_ENTRYPOINT=sdk-cli`, tmp cwd): no output, exit 0.
`python3 tests/test_product_call_isolation.py`: Ran 5 tests, OK.

Sizes: `wc -c skills/compact-prep/SKILL.md` = 2527. Lines: clear-resume.py 66, test 74, merge_settings.py 145, SKILL.md 61 (all <=200). docs/compact-prep-why.md is 304 lines (moved prose, not source).

Old MINIMUM PATH commands still present: `turn-files.py --session`, `ml record`, `## Active Resume Point`, `.now.md`, push (now named: `tools/git-sync.sh`), CONTINUE block.

`bash tools/skill-drift.sh` after install:
```
skill-drift: 16 copies in sync
```

## Settings diff (~/.claude/settings.json, `json.tool --sort-keys` before vs after)
Dry-run on a copy first, then live; both identical:
```
  merged 1 new entries, removed 0 retired (idempotent).
185a186,194
>             },
>             {
>                 "hooks": [
>                     {
>                         "command": "python3 \"$HOME/.claude/hooks/clear-resume.py\"",
>                         "type": "command"
>                     }
>                 ],
>                 "matcher": "clear"
```
Keys outside `hooks`: unchanged. Only SessionStart changed. Backup: `~/.claude/settings.json.bak.1791047593`.

## Risks / open
- manifest-guard will alert next SessionStart (CHANGED settings.json, ADDED clear-resume.py; nothing else). Not self-blessed. Ro: `python3 ~/.claude/hooks/manifest-guard.py --bless`.
- `.now.md` may appear twice after /clear when CONTINUE.md is missing: northstar-inject.py already injects NOW on SessionStart. Small (<=5 lines); spec asked for the fallback.
- T4 live check (compact-prep -> /clear -> agent states NEXT unprompted) needs an interactive session; not runnable from a background job.


---

## Fix round after audit (u4-u5-audit.md: PASS WITH FIXES), 2026-10-03

Coordinator decisions applied:
- (a) `.now.md` fallback DROPPED. clear-resume injects CONTINUE.md or nothing; northstar-inject.py owns NOW on SessionStart. Fixes LOW #7 (duplicate) and MEDIUM #4 (unreadable CONTINUE suppressed the fallback; there is no fallback now, and OSError -> silence).
- (b) Byte cap: reads 1,500 bytes, slices to 1,500 minus header bytes, decodes `utf-8, errors="ignore"`. The whole injection is <=1,500 UTF-8 bytes, header included. Fixes MEDIUM #1.
- (c) Root = `git -C <cwd> rev-parse --show-toplevel` (handles linked worktrees, ignores nested `.planning`); falls back to cwd. Fixes MEDIUM #2.
- (d) Non-dict, invalid or empty stdin: exit 0, no stdout, no stderr. Fixes MEDIUM #3.
- (e) Tests 5 -> 8 (`tests/test_clear_resume.py`, 104 lines): byte cap with `é中` multibyte text, product-call silence (`sdk-cli` + tmp cwd, source=clear), bad stdin (`[]`, `null`, `7`, `not json`, empty), linked-worktree root with a decoy `pkg/.planning/CONTINUE.md`. The old .now.md cases became stale -> silent and missing -> silent. Fixes MEDIUM #5.
- (f) compact-prep: "the repo's STATE file (.planning/STATE.md or STATE_CURRENT.md; use the existing one)". The SURVIVES/POINTERS/broken-build lines now say "STATE file". Fixes MEDIUM #6.

Sizes: hooks/clear-resume.py 65 lines; tests 104; SKILL.md 2,602 B.

### Test output (repo copy, verbatim)
```
test_bad_stdin_is_silent (__main__.T) ... ok
test_byte_cap_multibyte (__main__.T) ... ok
test_clear_with_fresh_continue (__main__.T) ... ok
test_linked_worktree_root (__main__.T) ... ok
test_no_continue_is_silent (__main__.T) ... ok
test_non_clear_source_is_silent (__main__.T) ... ok
test_product_call_is_silent (__main__.T) ... ok
test_stale_continue_is_silent (__main__.T) ... ok
Ran 8 tests in 0.857s
OK
```
Live copy (`HOOKS_DIR=~/.claude/hooks`): Ran 8 tests, OK. `cmp` repo vs live hook: identical. `tests/test_product_call_isolation.py`: OK.

### Mutation checks (run on a temp copy via HOOKS_DIR; repo file never edited)
```
=== MUTATION 1: remove byte cap (read whole file, no byte slice)
FAIL: test_byte_cap_multibyte (__main__.T)
Ran 8 tests in 0.580s
FAILED (failures=1)
=== MUTATION 2: old .git-dir/.planning walk instead of git rev-parse
FAIL: test_linked_worktree_root (__main__.T)
Ran 8 tests in 0.535s
FAILED (failures=1)
```
Unmutated repo copy afterwards: OK.

### Install
```
skill-drift: 16 copies in sync
  merged 0 new entries, removed 0 retired (idempotent).
settings-unchanged
```
manifest-guard still alerts only on the two expected items (CHANGED ~/.claude/settings.json, ADDED ~/.claude/hooks/clear-resume.py). Not self-blessed; Ro: `python3 ~/.claude/hooks/manifest-guard.py --bless`.

Superseded above: the earlier ".now.md fallback" bullet and the "duplicate .now.md" risk no longer apply.
