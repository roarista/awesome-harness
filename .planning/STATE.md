# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-23 19:00Z UPDATE (wins over the lines below): #1331 MERGED 8531cdb8b. Ro 12-23: wording YES, no second ask (no students yet), store upload of 0.4.6 YES once both halves are merged and the wording is live. Wording = #1335 unit/EXT-LISTINGS-WORDING (28/28 touched tests, full gate not run). Phone lag = unit/LANDING-PHONE-SCROLL, dispatched 18:55Z: swipes on the comparison photos never scroll (touch-action:none, landing.css:61). HOLD all Intrn merges until intrn 3 says Ro's test sign-in is done.
- Ro wants one list of what each terminal does, and onboarding proven by ST1-ST8 (Intrnv3/.planning/RO-WALK-1222.md).
- 12-23 18:30Z flow mgr Intrn, hourly cron only. Ro 12-22: Claude for everything, no Codex, don't re-ask. Claude weekly was 93% at 12:39Z 12-23, resets ~2d6h after that: finish open units only.
- Merged: #1280 (posting relay checks), #1311 (person research consent checks). Deploys not checked live.
- Extension 0.4.6 is one shared release with intrn 4. My half = #1331 unit/EXT-POSTING-LISTINGS: audit 1 PASS WITH FIXES on 753cc406a, FIX 1 (one line + 2 tests) building from c2f0ad9ec. Their half = WALK-APPLY-FILL (#1324, in audit). Whoever lands second merges main; both use 0.4.6.
- No Web Store upload of any version from main until both halves are merged, Ro approves the wording, and the wording is live. Wording unit is mine after Ro's yes: apps/web/components/ext-install.tsx:27, apps/web/components/legal/privacy-collect.tsx:55, add "and the job details a page publishes for search engines". If Ro says no: scripts.ts visible header only.
- #1285 (c8420caae, audited, held): after #1331 merges, FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line. Merge only after 0.4.6 is published (its floor stops older extensions).
- #1330 unit/PERSON-GOOGLE-STOP: prompt v13 approved, in check_all; READY -> audit.
- Queued, no spec: research reads served only by the claiming device's own link (audit 3 of POSTING-RESEARCH-EVIDENCE, finding 2; extension-socket.ts:168 linkFor).
- AP1A-APPLICATION: stalled since 12-22, not on main; intrn 4 was told which files it touches. Inbox thread paging repeats a message when timestamps have microseconds (no unit).
- Before merging worker/contracts changes: ~/.claude/tools/intrn-runner-roll.sh --login-open prints clear, and message intrn 3.
- Lanes: intrn 4 = WALK-*, intrn 3 = onboarding, cntrl db = central units.


## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
