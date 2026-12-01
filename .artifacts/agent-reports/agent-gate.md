# Unit B — PreToolUse Agent gate

## Discovery and decision (before implementation)
REJECT adapting spawn-necessity.py: hooks/spawn-necessity.py:47-57 invokes the legacy shell router on every spawn (10s), :91-142 emits advisory context and session counts, :201-206 fails open. Its 206 lines already exceed this unit's ceiling, and neither policy caching nor blocking/spec enforcement exists.
REJECT adapting contract-nudge.py: hooks/contract-nudge.py:28-45 recognizes return contracts, :48-62 emits a once-per-session advisory. Replacing its purpose would conflate return formatting with this routing/spec gate.
ADAPT the small hook structure from hooks/subagent-rules.py:31-42 (SDK skip, event filter), :73-82 (offline selftest entry and silent fail-open). REUSE scripts/merge_settings.py:91-103 (per-matcher idempotent insertion).
REUSE Python stdlib JSON, regex, subprocess, pathlib and tempfile; no dependency is needed. REJECT _hookout.inject (:48-52): advisory additionalContext does not block dispatch; use PreToolUse permissionDecision=deny with permissionDecisionReason.
GATE: BUILD. Residual gap: one registered blocking Agent|Task hook, cached fmr policy, decision-ID allowance, prompt labels and offline regression coverage.

Recall: independently rerun agent claims; preserve dirty work; audit cross-family; verify meaning rather than bare substring presence. `ml search "agent routing hook"` returned these existing conventions. Memgraph query returned no matches. `graphify query` located spawn-necessity.py; source inspection above is authoritative.

## File plan and unit contract
| Path | Responsibility/interface | Before → budget |
| --- | --- | --- |
| hooks/agent-gate.py | PreToolUse stdin JSON; deny JSON or silent allow; --selftest | new → 150 |
| hooks/agent_gate_selftest.py | offline fixtures and subprocess regression checks | new → 200 |
| scripts/merge_settings.py | HOOKS Agent\|Task registration | 141 → 145 |
| templates/settings.json | same registration; compact existing JSON without semantic changes | 242 → 200 |
| .check-all.json | append selftest to existing base_command | 1 → 3 |
| .artifacts/agent-reports/agent-gate-build.md | builder evidence | new → 160 |
| .artifacts/agent-reports/agent-gate-audit.md | independent cross-family audit evidence | new → 160 |
| .artifacts/agent-reports/agent-gate.md | final report and runnable verification receipts | new → 200 |
| .now.md | NOW/LAST_VERIFIED/NEXT | 3 → 3 |

CONTEXT: unregistered advisory hooks above; live registrations in merge_settings.py and template. Dirty files belong to other work.
REUSE: source evidence and decisions above. SDK/fail-open structure is reusable; advisory behavior is not.
CHANGE: create one Agent|Task gate with conservation routing denial, anthropic decision-ID exception, codex/claude label enforcement, reasoned SPEC: n/a exemption, five-minute cache and five-second fmr timeout. Register it in both sources and append selftest to check-all.
GOAL: conserve=true rejects unapproved Claude-family dispatches; codex/claude require CONTEXT, REUSE, CHANGE, GOAL, VERIFY; codex-audit stays exempt from spec gate. Do not install live, touch fmr/SubagentStart/git hooks, commit, or alter unrelated files/.northstar.md.
VERIFY: offline selftest including positive/negative branches; four real-shaped CLI payloads; temp settings merger twice with exactly one registration; repository check-all; every changed file ≤200 lines; independently audit and inspect scoped staging.

## Routing
Builder receipt 6f4c5703: gpt-6.1-sol, medium; designated cross-family auditor claude-opus-5-5, medium. Audit-only receipt a62c888c selected the same Claude model; launch attempted but authentication failed (recorded abandoned). Build receipt remains pending audit.

## Implementation and verdict
Implemented (unstaged due sandbox): 99-line gate, offline test helper, one Agent|Task registration in each settings source and appended selftest. Template formatting compressed with every old JSON value preserved. No dependencies added.
VERDICT: IMPLEMENTED / VERIFICATION PASS / CROSS-FAMILY AUDIT PENDING.
Deny uses exit 0 with hookSpecificOutput.permissionDecision=deny (model sees permissionDecisionReason); allow and errors emit no bytes. Fixture env: AGENT_GATE_POLICY_PATH, AGENT_GATE_DECISIONS_PATH, AGENT_GATE_CACHE_PATH; FMR_HOME selects the real status-command directory. All fixture paths below were temporary.

## Selftest output
`python3 hooks/agent-gate.py --selftest` — exit 0. Actual stdout below; identical repeated lines compacted with their occurrence count.
```text

PASS process exits silently on stderr [×66]
PASS PreToolUse deny protocol [×29]
PASS Agent blocks Claude
PASS Task blocks Claude
PASS opus routing blocked
PASS opus48-audit routing blocked
PASS fork routing blocked
PASS general-purpose routing blocked
PASS Explore routing blocked
PASS Plan routing blocked
PASS None routing blocked
PASS codex routing allowed
PASS codex-audit routing allowed
PASS codex:codex-rescue routing allowed
PASS gemini routing allowed
PASS codex-audit has no spec gate
PASS codex requires CONTEXT
PASS codex requires REUSE
PASS codex requires CHANGE
PASS codex requires GOAL
PASS codex requires VERIFY
PASS codex accepts labels [×3]
PASS claude requires CONTEXT
PASS claude requires REUSE
PASS claude requires CHANGE
PASS claude requires GOAL
PASS claude requires VERIFY
PASS claude accepts labels [×3]
PASS inline labels insufficient
PASS reasoned research exemption
PASS empty exemption rejected 'SPEC: n/a'
PASS empty exemption rejected 'SPEC: n/a   '
PASS empty exemption rejected 'SPEC: n/a **'
PASS empty exemption rejected 'SPEC: n/a --'
PASS builder-id allows Claude
PASS audit-id allows Claude
PASS inline ID accepted
PASS unknown blocked
PASS other-id blocked
PASS ID does not waive spec
PASS escape routing only
PASS escape allows complete Claude
PASS false/missing policy allows Claude [×3]
PASS invalid policy fails open [×4]
PASS invalid payload fails open [×5]
PASS unrelated tool ignored
PASS other event ignored
PASS missing policy fails open
PASS missing decisions fails open
PASS broken decisions fails open
PASS SDK prefix skips
PASS SDK on enforces
PASS off skips
PASS off beats SDK opt-in
PASS fresh cache used
PASS expired cache refreshed
PASS fmr command/cwd/5s timeout
PASS refresh persists cache
PASS absent cache refreshed
PASS fmr timeout fails open silent
PASS bad cache fails open
167 checks; 0 failures
```

## Mutation proof
Independent disposable copies: remove/break each branch, run the same selftest; every mutant returned nonzero. Cache mutant throws before completing rather than reporting a named FAIL; it cannot pass unnoticed.
```text
routing removed: exit=1; FAIL Agent blocks Claude
spec gate removed: exit=1; FAIL codex requires CONTEXT
ID anthropic allow removed: exit=1; FAIL builder-id allows Claude
SDK skip removed: exit=1; FAIL SDK prefix skips
kill switch removed: exit=1; FAIL off skips
escape removed: exit=1; FAIL claude requires CONTEXT
cache TTL removed: exit=1; TypeError: the JSON object must be str, bytes or bytearray, not MagicMock
fmr timeout wrong: exit=1; FAIL fmr command/cwd/5s timeout
fail-open removed: exit=1; FAIL process exits silently on stderr
exemption removed: exit=1; FAIL reasoned research exemption
missing policy conserves: exit=1; FAIL false/missing policy allows Claude
PASS: 11/11 broken implementations rejected.
```

## Four real-shaped stdin pipe runs
Command for each: `python3 hooks/agent-gate.py`; subprocess.run(input=JSON, capture_output=True) feeds its stdin pipe. Conservation fixture true; valid ID has an anthropic auditor and openai builder. All four assertions passed, including deny protocol and empty stderr.
```text
PAYLOAD claude no ID: {"session_id": "unit-b-fixture", "transcript_path": "/tmp/unit-b-transcript.jsonl", "cwd": "/Users/rodrigoarista/Downloads/awesome-harness", "permission_mode": "default", "hook_event_name": "PreToolUse", "tool_name": "Agent", "tool_use_id": "toolu_fixture", "tool_input": {"description": "claude no ID", "subagent_type": "claude", "prompt": "CONTEXT: fixture\nREUSE: existing\nCHANGE: gate\nGOAL: block\nVERIFY: test"}}
EXIT 0; STDOUT {"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": "Claude weekly is scarce; use `codex` (builds) / `codex-audit` (audits) or run route-model.sh and pass its ID: <fmr id>."}}; STDERR <empty>
PAYLOAD claude valid ID: {"session_id": "unit-b-fixture", "transcript_path": "/tmp/unit-b-transcript.jsonl", "cwd": "/Users/rodrigoarista/Downloads/awesome-harness", "permission_mode": "default", "hook_event_name": "PreToolUse", "tool_name": "Agent", "tool_use_id": "toolu_fixture", "tool_input": {"description": "claude valid ID", "subagent_type": "claude", "prompt": "CONTEXT: fixture\nREUSE: existing\nCHANGE: gate\nGOAL: block\nVERIFY: test\nID: fixture-anthropic"}}
EXIT 0; STDOUT <empty>; STDERR <empty>
PAYLOAD codex missing GOAL: {"session_id": "unit-b-fixture", "transcript_path": "/tmp/unit-b-transcript.jsonl", "cwd": "/Users/rodrigoarista/Downloads/awesome-harness", "permission_mode": "default", "hook_event_name": "PreToolUse", "tool_name": "Agent", "tool_use_id": "toolu_fixture", "tool_input": {"description": "codex missing GOAL", "subagent_type": "codex", "prompt": "CONTEXT: fixture\nREUSE: existing\nCHANGE: gate\nVERIFY: test"}}
EXIT 0; STDOUT {"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": "Missing spec labels: GOAL. Use SPEC: n/a with a reason for research/questions."}}; STDERR <empty>
PAYLOAD codex-audit: {"session_id": "unit-b-fixture", "transcript_path": "/tmp/unit-b-transcript.jsonl", "cwd": "/Users/rodrigoarista/Downloads/awesome-harness", "permission_mode": "default", "hook_event_name": "PreToolUse", "tool_name": "Agent", "tool_use_id": "toolu_fixture", "tool_input": {"description": "codex-audit", "subagent_type": "codex-audit", "prompt": "audit diff"}}
EXIT 0; STDOUT <empty>; STDERR <empty>
```

## Settings merger, twice
Temporary copy of HEAD:templates/settings.json; no live settings writes. The template's new gate entry was removed in memory and the entire remaining parsed JSON compared equal to HEAD.
```text
RUN 1: python3 scripts/merge_settings.py <temporary settings copy>
backed up existing settings → settings.json.bak.1792601595
  merged 1 new entries, removed 0 retired (idempotent).
gate count=1
RUN 2: python3 scripts/merge_settings.py <temporary settings copy>
backed up existing settings → settings.json.bak.1792601596
  merged 0 new entries, removed 0 retired (idempotent).
gate count=1
PASS: twice-run byte-identical idempotency; exactly one Agent|Task gate; template preserves all existing settings.
```

## Repository check-all
`HOME=<new temporary directory> bash tools/check-all/check_all.sh` — exit 0. Isolation prevents runner's unconditional stamp at tools/check-all/check_all.sh:497-503 from targeting live ~/.claude. The builder's initial unisolated run attempted that stamp but sandbox denied it; the safe reruns succeeded.
```text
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
Existing advisory warnings: old oversized files, one TODO file, semgrep failure creating the system X509 trust store (empty trust anchors). All hard checks passed; no semgrep success is claimed.

## Independent audit and handoff
Claude auditor launch failed before reading code: `Not logged in · Please run /login`, exit 1. Read-only default `claude auth status --json` also returned exit 1, loggedIn=false, authMethod=none. Credential lookup unavailable (exit 44); isolated auth/runtime files removed. Full status: agent-gate-audit.md. No independent audit verdict is claimed; authenticated Claude audit is the next action before live installation.
Prepared scope: five implementation/config files, three Unit B reports and .now.md. Staging was attempted with an explicit nine-path git add, but the sandbox denied `.git/index.lock`: `Operation not permitted`. No files were staged. All are ≤200 lines; unrelated dirty-file hashes match their baseline. No commit, live settings install, .northstar.md or unrelated dirty-file edits. STATE was left unchanged to avoid an unrelated oversized-file rewrite; .now.md is this unit's resume point.

## Fix unit (audit REJECT of Unit B, 2026-10-21)
- templates/settings.json: 251 -> 189 lines (ratchet <=200). Value-identical except added PreToolUse matcher 'Agent|Task' -> python3 "$HOME/.claude/hooks/agent-gate.py". Top-level keys and non-hook fields equal HEAD.
- hooks/agent_gate_selftest.py: added outcome-only ID check ('outcome ID cannot allow Claude').
- Selftest (real gate): 170 checks; 0 failures, exit 0.
- Mutation (kind guard removed in temp copy): FAIL outcome ID cannot allow Claude / 169 checks; 1 failures, exit 1. Real file untouched.
- Not committed.
