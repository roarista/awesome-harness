# Audit: scout-prior-memory unit

## Verdict
**PASS** — The implementation satisfies all spec requirements and verification checks.

## Findings (ranked worst-first)

1. **LOW — potential duplicates across directories:** If the same report file (by name) exists in both `~/Downloads` and `~/Downloads/_inbox-harness`, it will be counted twice and consume two of the three slots. The spec does not explicitly require deduplication.

## Verification Results

| Check | Exit Code | Result |
|-------|-----------|--------|
| 1. Bash syntax (`/bin/bash -n`) | 0 | ✓ Pass |
| 2. Standalone PRIOR with real HOME | 0 | ✓ Returns 3 paths, newest first by ISO date |
| 3. Standalone PRIOR with empty HOME (`set -u`) | 0 | ✓ Empty PRIOR, PROMPT unchanged, no unbound variable error |
| 4. Byte-identical to ~/.claude copy | 0 | ✓ No diff |
| 5. File length | — | ✓ 66 lines (under 80-line limit) |

### Sample output (verification #2)
Real reports found and ordered newest-first:
```
/Users/rodrigoarista/Downloads/_inbox-harness/HARNESS_SCOUT_2026-09-28.md
/Users/rodrigoarista/Downloads/_inbox-harness/HARNESS_SCOUT_2026-09-21.md
/Users/rodrigoarista/Downloads/_inbox-harness/HARNESS_SCOUT_2026-08-31.md
```

## Spec Compliance

✓ Computes 3 newest prior report files (regular files only)  
✓ Searches both `~/Downloads` and `~/Downloads/_inbox-harness`  
✓ Excludes today's date (HARNESS_SCOUT_$DATE format)  
✓ Orders newest first by filename date (ISO format, reverse sort)  
✓ Appends sentence + paths to PROMPT when found  
✓ PROMPT unchanged when no reports exist  
✓ File under 80 lines (66 actual)  
✓ `set -u` safety: no unbound variable traps  
✓ Glob safety: unexpanded globs produce empty, not literal strings  
✓ Sort order handles `_run2` suffixes correctly  
✓ Proper quoting preserves spaces in `$HOME`  

## Judgment Axes

### Correct
The implementation matches the spec completely. All VERIFY commands passed. Edge cases (empty HOME, today's exclusion, date ordering) behave correctly.

### Honest
No false claims. The code does exactly what it says: finds 3 newest reports (or fewer), excludes today, and conditionally appends to PROMPT. The `set -u` flag in the test confirms unbound variable safety.

### Lazy Enough
The snippet is minimal: 4 lines of logic, no new dependencies. The glob + sort + head pipeline is the standard approach; no abstraction overhead.

## Audit Performed
- Invoked Codex companion in read-only mode
- Ran syntax check, 3 subprocess tests, byte-identical check, line count
- Examined actual file at /Users/rodrigoarista/Downloads/awesome-harness/tools/run-harness-scout.sh (lines 42–48)
- Reviewed quoting, glob safety, sort order, set -u safety, deduplication
