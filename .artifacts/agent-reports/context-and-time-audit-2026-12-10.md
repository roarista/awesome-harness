# Context + time audit, 2026-12-10 (main session; transcripts 12-06..12-10)
## Context
- Window 1M, autocompact 60% (~588K). Autocompact rarely fires; Ro clears by hand at ~300K.
- Cowboys chat 1b39c4e8: start 63K, call5 137K, call10 224K, call30 320K (=68% left).
- Startup 63-78K; near-empty sessions 42-49K. /awesomeharness itself <1K tokens. Adders: 125 skills (~31K chars), agents 14K, MCP instructions 12K, deferred tool names 13K, memory indexes (jobs 33KB, virality 26KB, Consulting 15KB).
- Jump at ~2026-12-09T21:00Z in ALL projects: growth/call 1,379 -> 3,578 tokens; avg Bash output 1,227 -> 5,147 chars; `cat` in 13% -> 31% of commands; calls to reach 200K ~90 -> 34. Trigger NOT found (same CLI 2.1.332, tool schemas, both effort levels; no hook edits then).
- Bash output cap would cut shell text since the jump: 8K chars -33%, 10K -25%. BASH_MAX_OUTPUT_LENGTH not yet tested.
- hooks/session-checkpoint.py tells agents to compact every 150 tool calls regardless of room left.
## Time (hours summed over parallel chats, approximate, gaps capped 2h)
- waiting on background agents ~149h; model ~21h; waiting on Ro ~272h (includes sleep). Shell: deploy/curl waits 8.0h, git commit+push hooks 3.8h, tests 3.1h, check_all 1.8h, verify-run 0.7h, trellis/tsc/lint run directly 0.1h (Trellis inside hooks is NOT separated).
- Subagents: codex n=238 med 8.6m; claude 98 / 9.1m; codex-audit 238 / 3.2m; opus 95 / 0.9m.
- Outcomes 253: pass 89, pass_with_fixes 93, reject 44, reworked 25, abandoned 2. codex-audit REJECT 145/231; opus 16/95 (different builders, not comparable).
- 161 rejections: ~35 procedural by keyword (VERIFY not run, no receipt, pre-existing failure), ~126 name a defect; some are absurd edges (Consulting "fix9").
- Cloud: 135 specs since 12-06, 40 dispatched >1x; dispatch->push median codex 8.3m, claude 12.6m.
- Intrnv3 CI: success 62-106 min; last 60 runs 42 cancelled, 6 success; main unprotected, PRs merge without waiting. One job: scripts/cloud-gate.sh -> check_all.sh + e2e, sequential.
- Harness blocks since 12-06: irreversible-pause 99, Agent spec-label denials 26, Claude-scarce denials 10.
## Proposal (Ro has NOT approved)
Keep one cross-family audit + one fix check, cloud builds, focused tests, secret/deletion guards. Change: reject only new realistic bugs (strict for money/login/data loss); visual/copy = build + screenshot; Intrn CI parallel <15 min and gating. Drop: duplicate verify-run, checkpoint nag, .now.md commit block, file-length/pre-existing Trellis rejects. Trial on 10 units vs baseline 27% rework. Context: output cap, reader agent, trim startup.
