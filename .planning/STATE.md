# awesome-harness — State
Canonical policy: .northstar.md. History: STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md (verbatim).

## Active Resume Point
2026-12-08: Restored the installed Codex router from `tools/route-model.sh`. The dispatcher and router tests and fast repo gate passed. Claude Cloud verified Linux and a clean checkout at `34828d3` via the dispatcher PTY. Codex Desktop lists `awesome-harness` as runnable. Both Mac CLIs, signed into the expected account, reject the old and current IDs during environment discovery. The earlier managed environment smoke hit a separate proxy 403 when it tried a nested `codex exec`.
Next: Verify the saved Codex environment on a fresh checkout, then enable automated Codex dispatch once the CLI discovers it.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.
