# Audit Report: Commit 5b34d51 (Context Diet U4, U5)

**Audit Date:** 2026-10-03  
**Auditor:** Codex CLI (codex-companion.mjs, read-only mode)  
**Commit:** 5b34d51 "feat: /clear handoff hook + compact-prep 17.5K->2.5K (context diet U4, U5)"  
**Verdict:** PASS WITH FIXES

## Summary

Found 6 MEDIUM defects in the hook implementation and test coverage. U5 (compact-prep size target) is correct. U4 (clear-resume hook) has ordinary-case correctness but edge-case failures: byte-size bounds, root discovery, error handling, and test gaps. No CRITICAL or HIGH issues demonstrated in normal use.

## Findings by Severity

### MEDIUM (6 findings)

1. **1,500-byte cap is actually a character cap** — `hooks/clear-resume.py:31`
   - `read(cont, CAP)` reads characters, not bytes. Reproduced oversized outputs:
     - 3,000 bytes from 1,500 Unicode `é` characters
     - 4,500 bytes from invalid UTF-8 replacement characters (`�`)
   - **Fix:** Read bounded bytes and decode without exceeding UTF-8 byte budget.

2. **Root discovery selects wrong project on linked worktrees** — `hooks/clear-resume.py:23`
   - `.git` directory check does not handle `.git` files (linked worktrees).
   - Nested `.planning` can prematurely stop the walk.
   - Discovery may reach parent repository instead of current project.
   - **Fix:** Prefer explicit `CLAUDE_PROJECT_DIR`; recognize and follow `.git` files.

3. **Valid non-object JSON crashes the hook** — `hooks/clear-resume.py:55`
   - `payload.get("source")` called on non-dict (e.g., `[]`, `null` JSON) raises `AttributeError`.
   - Exit code 1 with traceback instead of graceful failure.
   - **Fix:** Validate payload is a dictionary after parse.

4. **Unreadable CONTINUE suppresses available fallback** — `hooks/clear-resume.py:38`
   - Read/stat errors from `block()` bubble up; `main()` swallows them (line 60 `pass`).
   - If CONTINUE is unreadable (PermissionError), `.now.md` fallback never runs.
   - **Reproduced:** chmod 000 on CONTINUE.md, hook outputs nothing instead of fallback.
   - **Fix:** Catch I/O errors per candidate file; proceed to next candidate.

5. **Tests miss byte-cap defect and clear-specific product isolation** — `tests/test_clear_resume.py:48`, `test_product_call_isolation.py:61`
   - `test_clear_resume.py:48` asserts `len(text) <= 5` (character count, not bytes).
   - Does not catch Unicode-inflated output.
   - `test_product_call_isolation.py` always supplies `source=startup` (never `clear`).
   - Clear-resume product guard is not verified.
   - **Fix:** Add byte-length assertions with multibyte fixtures; add `source=clear` product case.

6. **Shortened SKILL narrows STATE handling** — `skills/compact-prep/SKILL.md:17`
   - Hardcodes `.planning/STATE.md` (new).
   - Old MINIMUM PATH used `STATE.md` (may be in root or `.planning`).
   - Fresh agent in a root-STATE repo may update the wrong file.
   - **Fix:** Document "use the existing STATE.md location" and reference old SKILL.md if needed.

### LOW (1 finding)

7. **Duplicate .now.md injection is conditional but real** — `hooks/northstar-inject.py` vs. `hooks/clear-resume.py`
   - Both `northstar-inject.py` (line 5–6) and `clear-resume.py` (fallback) inject NOW/CONTINUE on SessionStart.
   - With active north star, both hooks emit NOW → duplicate context (~5–10 lines).
   - **Impact:** Minor (< 50 bytes); .now.md is capped at 5 lines anyway.
   - **Mitigation:** Keep clear-resume fallback for projects where northstar-inject is silent; coordinate suppression for duplicate cases.

## Verification Results

**Passed:**
- 2,527-byte `skills/compact-prep/SKILL.md` (under 3,000 B limit) ✓
- 66-line `hooks/clear-resume.py` (under 80-line goal) ✓
- 16 installed skills in sync after `tools/skill-drift.sh` ✓
- Live hook identical to repo copy ✓
- Live settings merge idempotent (1 entry added, 0 on repeat) ✓
- Python test suites pass (5+5 tests, 0.169s + 7.759s) ✓

**Covered by Codex audit:**
- Direct `clear-resume.py` run with fresh CONTINUE.md ✓
- Non-clear sources silent ✓
- Settings.json merge produces correct hook entry ✓
- File read, stat, JSON parse error cases (edge reproductions)

**Not verified** (would require write access or interactive session):
- Interactive `/compact-prep` → `/clear` → agent NEXT behavior (T4 spec requirement)
- Live manifest-guard re-blessing workflow
- Full suite of test edge cases with permission/symlink/filesystem errors

## Assessed Against Spec (U4 + U5)

**Correct:**
- U5: Skill size (2,527 B ≤ 3,000), MINIMUM PATH intact, AT-RISK check present, CONTINUE template complete, `/clear` instruction added. ✓
- U4: Registration in `merge_settings.py` present and idempotent. ✓
- U4: Ordinary path (fresh CONTINUE, stale fallback, non-clear silent) works. ✓
- U4: Byte cap *intended* but not *implemented* correctly (multibyte UTF-8 overflow). ✗

**Honest:**
- Builder's claim "PASS on every VERIFY item" is overstated (tests don't cover multibyte / product-call-clear edge cases).
- Builder's disclosure that interactive compact-prep → `/clear` check "needs an interactive session" is accurate.
- Passing current test suites does not prove edge cases now known to fail.

**Lazy enough:**
- Implementation reuses `_hookout` appropriately; 66 lines is compact.
- Fixes should remain local (byte handling, error handling, test expansion).
- No new framework needed.

## Next Steps (Ro, for redispatch)

1. **Fix byte-cap:** Change `read(path, limit)` to read limit bytes and decode safely.
2. **Fix root discovery:** Check `CLAUDE_PROJECT_DIR` first; follow `.git` files.
3. **Fix JSON validation:** Ensure payload is a dict before calling `.get()`.
4. **Fix fallback chain:** Catch I/O per candidate, proceed to next.
5. **Expand tests:** Add multibyte UTF-8 fixtures (é, 中文, replacement chars); add `source=clear` product case.
6. **Document STATE:** Clarify that .planning/STATE.md is new; reference old behavior.
7. **Coordinate NOW:** Decide on suppression for duplicate .now.md between hooks (LOW impact; defer).

---

**Audit performed by:** Codex CLI codex-companion.mjs in read-only mode  
**Exit code:** 0 (completed successfully)  
**Scope:** All five files changed in commit, all test suites, all VERIFY commands, edge case reproductions  
**Artifacts:** None written (read-only session)
