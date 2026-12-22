# CLAUDE-ONLY-1222 audit (Claude Sonnet, read-only; fmr ec10da75)

VERDICT: PASS (final round)

Round 1: REJECT. HIGH: with no usable Claude model (fmr exit 3), route-model.sh fell back to a Codex table. LOW: wait.py ignored ask_first; misleading override note.
Fix: exit 3 prints DO-NOT-LAUNCH; the fallback table is Claude only; wait.py skips ask_first; note reworded.
Round 2: PASS. Open LOW: no test covers the wait.py skip; the broken-fmr --model path still prints AGENT: general-purpose. Real timeout path (exit 124) not run.
Tests: free-model-router 187 OK (2 skipped); test_route_dispatch.sh all pass.
