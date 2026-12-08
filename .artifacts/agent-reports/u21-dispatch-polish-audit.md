# U21 dispatch-polish audit (Claude sonnet via opus, cross-family; builder Codex cloud)
Round 1 (1087675): PASS WITH FIXES. Checklist 1-8 MET. LOW: OSC-title strip untested; empty DISPATCH_CODEX_WAIT rejected (was default 25).
Fix round (315c554, Codex cloud): both fixed. Orchestrator verified: verify-run PASS, 31/31 tests, mutation (drop OSC strip) -> "FAIL: Codex OSC title".
VERDICT: PASS
