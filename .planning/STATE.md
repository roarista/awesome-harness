# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-16 ~11:45Z: flow mgr for Intrn (15m sweep cron is session-only: re-create). Merged today: #943 P3, #944 consent, #945 main reds, #946 R4, #947 hero, #948 RESUME-FALLBACK-VISIBLE (mine), #951 settings small fixes, #952 SETTINGS-EXT-LIVE.
- UI test lanes (Ro): i2 = email/setup, f2 = apply/research. Feature list + findings log: Intrnv3/.planning/FEATURE-LIST-1216.md. Live findings: tailor ships master (cause resume_title_invalid), answers used first-run facts, Start application no-op; f2 fixing (APPLY-START-NOOP, ANSWERS-WRONG-FACTS in landcheck; TAILOR-SHIPS-MASTER re-dispatched 08:55Z PT).
- Mine: EMAIL-FIND-HEALTH FIX 1 building (cap 57014 retries at 5, no-double-charge test); old LANDCHECK-EMAIL-FIND-HEALTH ran on pre-fix head: re-run after READY, Claude fix check, then merge.
- Apply plan DRAFT awaiting Ro: Intrnv3/.planning/NORTH-STAR-APPLY-DRAFT.md (map: .artifacts/agent-reports/internet-kinds-map-1216.md).

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
