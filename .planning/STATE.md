# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
Flow mgr Intrn, 12-16 night after Codex reset (Codex 16%, Claude 81%/7d). Merged tonight #981-#990 + #949 (EMAIL-FIND-HEALTH, narrowed to time_cap retry cap 4; 0b9659d46). Worker on Render auto-deploys per main commit (#989, #990 live). In flight: VITE-BUMP (mine, unit/VITE-BUMP, critical vite RCE on main; repo gate running) -> merge on landcheck green; f2: AP2A landcheck GREEN (verify head, merge), AP1L landcheck finishing, TAILOR-TITLE-LIVE (simplified) + TAILOR-FACTS-OVERRIDE FIX 1 gates; i2: EMAIL-FIND-INDEX landcheck; i4: APPS-GRID + CHAT-HOME local gates -> merge, BILLING-STATUS-V2 ANSWER 3; i3: worker only, next R1 live test (fly login done by Ro) - needs a student with Codex headroom + unresearched people (6a12bf51 plan_limit to 12-21, all researched). Ro list: apps_50-after-expiry policy, real call test, ext 0.4.0 Store upload after AP2A, codex loop on device 00634a9d (246 tasks/45s cycle tailor->answers->audit).
Next: 15m sweep (dispatch-cloud.sh --status in Intrnv3), merge VITE-BUMP on green, keep merges grouped <=30m (Render).

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
