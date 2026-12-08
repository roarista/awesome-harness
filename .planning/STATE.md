# awesome-harness — State
Canonical policy: .northstar.md. History: STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md (verbatim).

## Active Resume Point
2026-12-08: U21 merged (a007deb) and mirrored to ~/.claude/tools: Codex cloud dispatch prints one log line, DISPATCH_CODEX_WAIT validated before fork ("" = 25), --status one line per branch. Built by Codex cloud (round + fix round), Claude-audited PASS (.artifacts/agent-reports/u21-dispatch-polish-audit.md). Global CLAUDE.md now says `--codex` (no env); canary branch deleted. Session-rules audit: .artifacts/agent-reports/session-rules-audit-2026-12-08-audit.md (skill 92%, 0 forbidden agents, cloud gap 428 local vs 126 cloud; window predates the cloud nudge). Intrnv3 + Consulting CLAUDE.md stale local-builder lines replaced (local commits 497262d9b / 1dfc78f, not pushed).
Later 12-08 (888b932): pstack adopted lightly (docs/perf-check.md, auditor MEDIUM for unvetted perf claims, attack-the-premise in quality-gates); Codex $awesomeharness resynced; skill read fresh on every invocation, /clear gets a new session so the reinject guard never blocks.
Later 12-08 (U22): builders never wait for a human; QUESTION/BLOCKED surface in --status; main decides. OSC marker regression fixed (88aaa69).
Next: re-census ~2026-12-15; Ro decides launch gates vs WARN.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.
