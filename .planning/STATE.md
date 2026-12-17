# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
Flow mgr Intrn 12-17 ~03:30Z (Codex 23% used). Merged tonight: #949 #981-#995 (VITE-BUMP #992 = main supply gate now green; EMAIL-FIND-INDEX #993 0526 live; AP1L #995; CHAT-HOME #994; AP2A #991, ext 0.4.0 needs a Store upload). Lanes: f2 apply (TTL/FACTS/AP1D landcheck+audit; chain AP1D->AP1P->AP2B serial; f2 itself lagged ~1h twice); i2 joining apply (unstarted AP groups, coordinate with f2); i3 worker (PACKET-REBUILD-LOOP, PLAN-LIMIT-RECHECK, RESUME-FINGERPRINT-STABLE landchecks); i4 APPS-GRID, BILLING-STATUS-V2; meeting idle (real call test = Ro). Ro list on Intrnv3/.planning/RO-TRACKER.md: apps_50 after-expiry policy, ext 0.4.0 Store upload, real call test, R1 live test needs a fresh student.
Next: Ro wants Codex-subagent flow checks: every 15m `dispatch-cloud.sh --status` + flag READY units with no landcheck >20m (lane lag) + merge green; one ping per stuck lane.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
