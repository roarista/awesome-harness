# coach-fixes audit (fmr 928f8209; opus agent, claude-sonnet-5-5; transcribed by orchestrator — auditor is read-only)
VERDICT: PASS
- tests/test_coach_fixes.py 14 pass; 7/14 fail on git-archive HEAD copy (tests can fail).
- skill-reinject-guard: stdin payloads: 1st Skill allow, 2nd deny, startup keeps sentinel, compact deletes it, next allow; exit 0; reset hashes same tag as _hookout.once (L37-43).
- harness-coach.py 408 lines (<=413); --selftest pass; --no-model digest under fake HOME shows new labels, explicit 250 vs keyword 991, <=3 call-linked examples; telemetry uses same cutoff.
- token-discipline: Bash >20k one advisory/session; small silent; graphify-blindspot not on Bash.
- Missed risk: live PostToolUse Bash firing not observed; settings checked on template only.
