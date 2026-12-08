# U15 prune-hooks-tools (branch: unit/U15-prune-hooks-tools)
CONTEXT: .artifacts/agent-reports/cleanup-verify-callers.md rows marked SAFE (Ro approved pruning 2026-12-08). Only SAFE rows; UNSAFE rows (19, 27, 30, 36, 39, 40, 43) are untouched.
REUSE: git rm.
CHANGE: git rm -r: hooks/.bak-contextdiet/; hooks/retired/* except precompact-handoff.py; hooks/contract-nudge.py; hooks/spawn-necessity.py; hooks/phantom-edit-guard.py; hooks/main-edit-guard.py; hooks/advertised-command-guard.py; tests/advcmd-fuzz.py; hooks/kill-stuck-sessions.sh; tools/goal/goal_judge.py; tools/disk-report.sh; tools/state-budget-selftest.py; tools/desc-bytes.py; tools/gemini-opencode.sh; tools/launchd/; tools/harness-coach.py; tools/harness-coach.workstyle.md; templates/com.awesomeharness.harness-coach.plist; tests/test_coach_fixes.py. Fix the comment at tools/run-harness-scout.sh:5 that names main-edit-guard. If any path is missing or `rg` finds a NEW executing caller outside docs/archives, STOP and report instead of deleting it.
NOTE: .scratch/ is gitignored and absent in the clone; skip it. If pytest fails, report whether the failure exists on main too (run on main first).
FIX ROUND 2 (audit .artifacts/agent-reports/u14-u19-audit.md U15): delete hooks/retired/README.md too and update README.md:110 + scripts/merge_settings.py:70 comments that describe it; remove obsolete claims in tools/run-harness-scout.sh:40 (main-edit-guard), skills/harness-intel/SKILL.md:57, hooks/harness-usage-telemetry.py:5, tools/claudemd-trim.py:16 (harness-coach); fix .planning/HARNESS_DIRECTION.md:6 (gemini-opencode) or leave it if U16 archived that file. Extra VERIFY: test ! -e hooks/retired/README.md; ! rg -n "main-edit-guard|harness-coach" tools/run-harness-scout.sh skills/harness-intel/SKILL.md hooks/harness-usage-telemetry.py tools/claudemd-trim.py
OUT-OF-SCOPE: everything else, ~/.claude live copies, UNSAFE rows.
GOAL: the SAFE hook/tool paths are gone and the repo gates still pass.
VERIFY:
```bash
for p in hooks/.bak-contextdiet hooks/contract-nudge.py hooks/spawn-necessity.py hooks/phantom-edit-guard.py hooks/main-edit-guard.py hooks/advertised-command-guard.py tools/goal/goal_judge.py tools/disk-report.sh tools/launchd tools/harness-coach.py tests/test_coach_fixes.py; do test ! -e $p || exit 1; done
test -f hooks/retired/precompact-handoff.py && test -f tools/claudemd-trim.py
python3 hooks/subagent-rules.py --selftest >/dev/null && bash tools/git-hooks/test_gates2.sh >/dev/null && python3 hooks/agent-gate.py --selftest >/dev/null
python3 -m pytest -q tests 2>&1 | tail -3
```
