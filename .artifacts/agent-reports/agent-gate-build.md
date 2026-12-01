# Unit B builder receipt

REUSE: preimplementation decisions and file:line evidence are recorded in
[agent-gate.md](agent-gate.md), read before edits. ADAPT subagent-rules SDK and
silent fail-open structure; REJECT repurposing the two advisory hooks.

## Changes
- `hooks/agent-gate.py`: 99-line blocking PreToolUse gate, Agent and Task filtering,
  conservation policy, Claude family coverage, anthropic builder/auditor ID allowance,
  exact codex/claude spec enforcement and reasoned SPEC: n/a exemption.
- Five-minute policy cache; actual fmr subprocess checked with timeout=5;
  absent policy means not conserving. All exceptions return silent exit 0.
- Offline fixture paths: AGENT_GATE_POLICY_PATH, AGENT_GATE_DECISIONS_PATH,
  AGENT_GATE_CACHE_PATH. Defaults match the requested production paths.
- HARNESS_HOOKS=off disables; sdk* skips unless on; HARNESS_ALLOW_CLAUDE=1
  waives routing only. IDs can appear inline; labels must start lines.
- `hooks/agent_gate_selftest.py`: offline subprocess checks plus mocked policy-cache
  refresh and timeout checks. No fixture writes target live home paths.
- Added one Agent|Task registration to merger and template, preserved template
  values while compacting formatting; appended selftest without removing base gates.

## Verification
Actual selftest output (selected branch receipts; complete run at
`/tmp/agent-gate-selftest.txt`):
```
PASS Agent blocks Claude
PASS Task blocks Claude
PASS codex requires CONTEXT
PASS codex requires REUSE
PASS codex requires CHANGE
PASS codex requires GOAL
PASS codex requires VERIFY
PASS claude requires CONTEXT
PASS claude requires REUSE
PASS claude requires CHANGE
PASS claude requires GOAL
PASS claude requires VERIFY
PASS inline ID accepted
PASS fresh cache used
PASS expired cache refreshed
PASS fmr command/cwd/5s timeout
PASS refresh persists cache
PASS absent cache refreshed
PASS fmr timeout fails open silent
PASS bad cache fails open
167 checks; 0 failures
```

Actual check-all output (HOME pointed at a newly created /tmp directory to
keep the live Claude stamp untouched):
```
=== check-all READINESS TABLE (/Users/rodrigoarista/Downloads/awesome-harness) ===
CHECK           RESULT   RC    SUMMARY
------------------------------------------------------------
base-gate       pass     0     python3 hooks/subagent-rules.py --selftest >/dev/null && /bin/bash tools/git-hooks/test_gates2.sh >/dev/null && python3 hooks/agent-gate.py --selftest >/dev/null
file-size       warn     1     19 file(s) > 200 lines
no-TODO         warn     1     1 file(s) with TODO/FIXME/XXX
dup-code        skip     0     jscpd only for node — skipped
semgrep         warn     2     semgrep flagged ERROR-severity patterns — advisory, review & consider (not blocking); unscanned-count unknown
tests           skip     0     no test command found
claudemd-drift  pass     0     no CLAUDE.md drift
------------------------------------------------------------
OVERALL: READY (all hard checks passed; warns are non-blocking)
```

The initial ordinary check-all run also returned READY but attempted its
unconditional live-home stamp; sandbox denied that write. Repeated with isolated
HOME; no permission error and all hard checks passed. Existing size/TODO warnings
and the semgrep system-certificate failure remain advisory and outside this unit.

## Scope and assumptions
No staging, commits, live settings install, .now.md/STATE/.northstar edits, fmr edits,
or unrelated dirty-file edits. The orchestrator owns external payload/idempotency
receipts and final staging/report. Prompt exemption requires text containing a word
after n/a; an empty or punctuation-only reason is rejected. Unknown non-Claude agent
types receive no routing or spec restriction, matching the requested explicit lists.

Verdict: builder PASS; independent cross-family audit pending.
