# U1-U3 cloud audit, round 2 (split verbatim from u1-u3-cloud-audit.md lines 92-104; round 1 REJECT stays in that file)
## Round 2 (U2 @27ed5b1, U3 @eee8fa7, U1 unchanged @4bd6b18)
Codex companion read-only audit, ID 5bdff6a8. VERIFY re-run by wrapper: U2 selftest "200 checks; 0 failures" exit=0, grep PLAN_CHANGE_REQUIRED exit=0, TEMPLATE test exit=0; U3 bash -n exit=0, test_dispatch_cloud "ALL PASS" exit=0 (8 checks incl. ignored spec exit 3).

U1-verify-run: RESOLVED (unchanged, 4bd6b18). No new findings.
VERDICT-U1-verify-run: PASS

U2-spec-lock: RESOLVED. Research-exemption bypass: hooks/agent-gate.py:73-85 validates SPEC-FILE/SHA before exemption at :86; wrong SHA and missing file deny for codex and claude. RESOLVED. Unreadable spec: hooks/agent-gate.py:79-82 catches OSError and denies; hooks/agent_gate_selftest.py:79-84 injects PermissionError. No new findings. Lengths gate 113, selftest 148 (under 200).
VERDICT-U2-spec-lock: PASS

U3-dispatch-cloud: RESOLVED. tools/dispatch-cloud.sh:31-34 requires spec tracked in HEAD (exit 3); tests/test_dispatch_cloud.sh:50-56 ignored-spec refusal test. No new findings. Line counts: within limits per Codex (script and test both under 100/200; exact counts not re-measured by dispatcher). Live cloud launch not exercised (dry-run/refusal only).
VERDICT-U3-dispatch-cloud: PASS

VERDICT: PASS
