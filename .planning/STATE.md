# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-16 ~01:20Z: flow mgr. Google gmail.send review SUBMITTED (under review; video unlisted). Ro signed in 4:57 PM PT; trial RUN 1-8 running (msgs in ~/.claude/jobs/842ec728/tmp/trial-msgs-1215.txt). i3 guard cancels worker auto-builds during runs; one worker batch after.
- Rules learned: merge on green, no self-imposed windows; gates parallel w/ audits; agent fan-out lives in system prompt (memory agent-behavior-in-system-prompt-1215).
- Board: Intrnv3/.planning/RO-TRACKER.md FLOW BOARD (15m cron sweep, session-only).

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.
