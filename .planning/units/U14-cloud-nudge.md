# U14 cloud-nudge (branch: unit/U14-cloud-nudge)
CONTEXT: Census .artifacts/agent-reports/cloud-census-2026-12-08.md: ~5% of builder launches go to cloud. hooks/agent-gate.py (113 lines) is a PreToolUse hook on Agent; main() prints hookSpecificOutput at :102; approved() parses `ID:` at :46. route-model.sh:39 already prints "DISPATCH: cloud ... (local builder only with LOCAL-BUILD: <reason>)". Ro: warn + how-to, never block (no hard-blocking hooks, see docs/claude-md-rationale.md).
REUSE: agent-gate.py existing payload parsing and output; its --selftest.
CHANGE: hooks/agent-gate.py and its selftest file hooks/agent_gate_selftest.py (PLAN_CHANGE 2026-12-08): when subagent_type is a builder (codex, claude) and the prompt has no `LOCAL-BUILD:` line, add a non-blocking additionalContext warning (do not change permissionDecision): "Builders run in the cloud: commit+push the unit spec, then ~/.claude/tools/dispatch-cloud.sh <spec> (Codex: --codex <env>, currently blocked: CLI sees no envs). To build locally put `LOCAL-BUILD: <reason>` in the prompt." Existing deny behaviour unchanged. Add selftest cases: builder w/o LOCAL-BUILD -> warning present + not denied; with LOCAL-BUILD -> no warning; auditor (codex-audit/opus) -> no warning. File stays <=200 lines.
OUT-OF-SCOPE: route-model.sh, dispatch-cloud.sh, settings.json, ~/.claude live copy.
GOAL: every local builder spawn shows the cloud how-to unless it gives a LOCAL-BUILD reason; nothing is blocked by the new code.
VERIFY:
```bash
python3 hooks/agent-gate.py --selftest
test $(wc -l < hooks/agent-gate.py) -le 200
grep -q 'LOCAL-BUILD' hooks/agent-gate.py
bash tools/git-hooks/test_gates2.sh >/dev/null
```
