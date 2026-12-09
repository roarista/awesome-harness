# U23 browser-work-to-cloud (branch: unit/U23-browser-work-to-cloud)
CONTEXT: 2026-12-09 04:04 Ro's Mac hit memory exhaustion and had to restart (/Library/Logs/DiagnosticReports/JetsamEvent-2026-12-09-040417.ips: 60 chrome-headless-shell 8.5 GB + 7 VTDecoderXPCService 20.5 GB). Cause: local subagents running Playwright/video work in parallel (Resumes inspo-board sweeps x3, home product-proto, Consulting reanimate). Ro's decision: browser/video work that does not need Mac-only files or a logged-in browser goes to the cloud. hooks/agent-gate.py nudge() (:100-111) only nudges `codex`/`claude` builder spawns and is fully silenced by `SPEC: n/a` or any `LOCAL-BUILD:` line, so browser sweeps never get a nudge.
REUSE: nudge(), CLOUD_NUDGE pattern, RESEARCH_SPEC/LOCAL-BUILD regexes, existing selftest in hooks/agent-gate.py (or hooks/agent_gate_selftest.py if that is where cases live).
CHANGE (only hooks/agent-gate.py and its selftest file):
1. New check, run BEFORE the SPEC: n/a / LOCAL-BUILD early returns, for ANY Agent/Task subagent_type: if the prompt matches (case-insensitive) `playwright|chromium|headless|puppeteer|ffmpeg|screenshot|frame by frame|video` and has no line `MAC-ONLY: <reason>` (same line-anchored style as LOCAL-BUILD), return BROWSER_NUDGE: "Browser/video work runs in the cloud: put it in a unit spec and ~/.claude/tools/dispatch-cloud.sh <spec> (cloud has Linux + headless Chromium). Run locally only for a logged-in browser or files that exist only on this Mac: add `MAC-ONLY: <reason>` to the prompt." Non-blocking (additionalContext, never deny), same output path as the cloud nudge.
2. Selftest cases (must fail on today's code): `claude` prompt with SPEC: n/a + "playwright sweep" -> BROWSER_NUDGE; `web-fetch`-style other type with "screenshot" -> BROWSER_NUDGE; same prompt with `MAC-ONLY: logged-in Instagram` -> no browser nudge; plain research prompt -> nothing; existing cases unchanged.
OUT-OF-SCOPE: deny logic, policy(), dispatch-cloud.sh, settings, skills, docs, ~/.claude live copies.
GOAL: every local subagent launch that does browser/video work without a MAC-ONLY reason gets a cloud how-to; nothing is blocked.
ANSWER (round 1, orchestrator): you were right, the VERIFY smoke prompt was wrong. It now has a SPEC: n/a reason. Keep deny logic unchanged and continue on the existing branch.
VERIFY:
```bash
python3 hooks/agent-gate.py --selftest     # exit 0, no FAIL
test $(wc -l < hooks/agent-gate.py) -le 200
echo '{"hook_event_name":"PreToolUse","tool_name":"Agent","tool_input":{"subagent_type":"codex","prompt":"ID: x\nSPEC: n/a research sweep of inspo sites\nrun a playwright sweep"}}' | HARNESS_HOOKS=on python3 hooks/agent-gate.py | grep -q 'MAC-ONLY'
```
