# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
12-18 ~21:30Z flow mgr Intrn. Plan: Intrnv3 origin/plan/browser-1218 (now incl. U12 email reading). Queued specs + lane prompts: origin/plan/lanes-1218.
Merged: U1 #1048, U3a #1049, U3b #1057, U4 #1059, U6a #1055, U6b #1050, U7 #1047. In landcheck: U3c #1058 (LANDCHECK-APPLY-READBACK-2), U5 #1060 (-2), billing #1051 (Ro approved merge on green), SERPAPI-GJOBS-DELETE. Audit-2: U2 EXT-LI-OPS.
Building (Claude cloud; Codex out to ~12-23): WORKER-WATERFALL-PROMPT/PLAN, RESEARCH-SUBAGENT-PACING, EXT-COPY-1/2, APPLY-SUBMIT-EXT-CLICK, APPLY-WALL-HANDOFF-EXT, E2E-STUDENT, CHAT-ASK-FACT/APPROVE-SUBMIT/NEEDS-YOU cards, U12 GMAIL units (agent dispatching).
Queued: APPLY-SUBMIT-EXT-CONFIRM, APPLY-ATTACH-EXT (after U3c), LI-EXT-SWITCH U8 (after U2), HEADLESS-DELETE U10, FORM-ON-ALL (after U9+E2E, Ro yes).
Session cron: 2-min flow sweep + bottleneck scan agent every 10 min (dies with session; recreate on resume).

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
