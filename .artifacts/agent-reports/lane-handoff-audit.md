VERDICT: PASS
(a) Fixed: staged Semgrep includes `T` (`check_all.sh:246`).
(b) Fixed: check-all’s skip condition no longer excludes code under `docs/` (`pre-commit:79`).
(c) Fixed: strict staging accepts `.now-<lane>.md`; shared `.now.md` remains required (`pre-commit:144–145`).
(d) Fixed: lane names capped at 32 characters; header bytes deducted from 1500-byte budget.
SG_EXCLUDES factoring preserves arguments, but adds exclusions for `worktrees`, `.worktrees`, `.artifacts`.
Northstar preserves no-lane behavior; lane-specific NOW/handoff selection intentionally changes.
Read-only; spawned nothing. Shell syntax passed; supplied test results accepted, not rerun.
