# Audit — Retire understand-gate (Codex-built)
VERDICT: PASS

## Scope
git diff of .gitignore + hooks/builder-fence.py; deletions of hooks/understand-gate.py and .understand-gate.

## Attacked & found sound
(a) Registration: ~/.claude/settings.json has NO PreToolUse(Task) matcher and no understand-gate entry; settings.local.json has none; .claude/settings*.json none. The only ~/.codex hits are session transcript logs, not hook config. install.sh copies via `cp -R hooks/.` (dir copy, not a per-file glob registration) and merge_settings.py only merges explicit matcher entries — understand-gate was never one. Confirmed truly unregistered → deletion is a no-op behaviorally.
(b) Callers/imports: rg across repo, ~/.claude/hooks, ~/.claude/tools shows no import/exec of understand-gate. All remaining textual references live in docs/audits, .artifacts, .planning (out of scope) and codex session logs. No live reference.
(c) Comment rewrite: the edit_intent branch returns (_context, False) → not blocked; main() prints it as additionalContext (exit 0). Only NORTHSTAR_WRITE returns True/exit 2. So the check is still nudge-only and the new comment ("covers hand-typed codex exec only") is accurate.
(d) `python3 -m py_compile hooks/builder-fence.py` → OK. `builder-fence.py --selftest` → "selftest passed".

## Findings
- LOW (hooks/builder-fence.py:50) new comment drops the explicit "NUDGE ONLY, never blocks" invariant that documented why this branch returns False while the northstar branch above returns True. Fix: append "(nudge only, never blocks)".
- LOW (informational, out of repo scope) live ~/.claude/hooks/understand-gate.py and its manifest/hooks.sha256 entry still exist; `cp -R` on reinstall won't remove them. Harmless (unregistered), but clean the live file to finish retiring it from the live surface.

No CRITICAL/HIGH/MEDIUM.
