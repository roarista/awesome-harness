# U20 codex-cloud-dispatch (branch: unit/U20-codex-cloud-dispatch)
CONTEXT: `codex cloud exec --env` always fails "no cloud environments" (CLI reads legacy envs only; .artifacts/agent-reports/codex-cloud-research-web.md, issue openai/codex#50182). Proven 2026-12-08 on Ro's Mac: `codex --cloud "<prompt>"` (codex-cli 0.174.0, no --env) starts a Codex Cloud task in the repo's environment; the task keeps running after the local client is killed at 25s and pushed branch unit/CANARY-codex-cloud ~45s after launch. tools/dispatch-cloud.sh:105-106 still uses `codex cloud exec --env "$CODEX_ENV"`; :108+ has the python3 pty launcher used for `claude --cloud`. hooks/agent-gate.py:100-106 cloud nudge also fires on `SPEC: n/a` research prompts (false positive).
REUSE: the existing pty launcher (PY) in dispatch-cloud.sh; tests/test_dispatch_cloud.sh fake-binary pattern (add DISPATCH_CODEX_BIN like DISPATCH_CLAUDE_BIN).
CHANGE:
1. tools/dispatch-cloud.sh: `--codex` takes NO argument. Codex path runs the same pty launcher on `${DISPATCH_CODEX_BIN:-codex} --cloud "$PROMPT"`, reading up to 25s, then kills the local client (cloud task continues). There is no session id: log line is `- <ts> codex-cloud <spec>`; success = launcher saw the title/spinner or exit without "Error:"; if output contains "Error:", print it and exit 1. Update header comments. --status keeps working (it reads branches). Keep <=200 lines.
2. tests/test_dispatch_cloud.sh: cases for codex path success (fake bin prints spinner text) and failure (fake bin prints "Error: ..."), and that `--codex X` (old form) is rejected or X treated as spec — pick rejecting with a clear message.
3. hooks/agent-gate.py: the cloud nudge skips prompts with a `SPEC: n/a` line; add a selftest case (in hooks/agent_gate_selftest.py).
4. ~/.claude references: update the router hint text if it is in this repo (tools/route-model.sh DISPATCH line mentions `--codex <env>` -> `--codex`). Do not touch ~/.claude copies.
FIX ROUND 1 (audit .artifacts/agent-reports/u20-codex-cloud-dispatch-audit.md, MEDIUM): add `DISPATCH_CODEX_WAIT` override (default 25) and two fake codex clients in tests/test_dispatch_cloud.sh that STAY OPEN past the wait: one printing the real markers (`☁️` title and a braille spinner char like ⠋) -> rc 0, one printing nothing -> rc 1. LOW: drop the literal `spinner` word from the success regex; match `☁️` or braille spinner chars U+2800-28FF. Continue on the existing branch.
OUT-OF-SCOPE: claude path behaviour, --status format, ~/.claude live copies.
GOAL: `dispatch-cloud.sh <spec> --codex` launches a Codex Cloud builder that works, with tests; research prompts no longer get the cloud nudge.
VERIFY:
```bash
bash tests/test_dispatch_cloud.sh
python3 hooks/agent-gate.py --selftest >/dev/null
! grep -q 'codex cloud exec' tools/dispatch-cloud.sh
grep -q -- '--cloud' tools/dispatch-cloud.sh && grep -q 'DISPATCH_CODEX_BIN' tools/dispatch-cloud.sh
test $(wc -l < tools/dispatch-cloud.sh) -le 200 && test $(wc -l < hooks/agent-gate.py) -le 200
```
