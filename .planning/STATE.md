# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-23 19:52Z flow mgr Intrn, hourly cron only. Claude for everything, no Codex (Ro 12-22, repeated 12-23). Ro reset the Claude weekly limit: fmr showed 0% used at 19:51Z.
- Merged today: #1331 (0.4.6 listings), #1335 (consent + privacy wording, seen live on /privacy), #1330 (paused Google, aefbd39fa; deploy not confirmed at 19:51Z). Full gate not rerun after #1330's one-line fix.
- unit/LANDING-PHONE-SCROLL: phone lag. Cause proven: swipes on comparison photos did not scroll. Photo and film changes written at d6094f44c, in screenshots + full gate. READY -> audit -> merge -> ask Ro to try it on the phone (Safari video smoothness cannot be proven here).
- Extension with form filling ships as 0.4.7, NOT 0.4.6 (intrn 4, 12-23 audit: main's 0.4.6 cannot load Ashby forms and would burn students' one retry). Never upload 0.4.6.
- Extension (was 0.4.6): Ro said YES 12-23 to the store upload once #1324 WALK-APPLY-FILL and WALK-FILL-SAVES are merged; intrn 4 will message. No second consent ask. Store still serves 0.4.3 (intrn 3, 19:20Z). Ro still owes intrn 4 the Ashby Submit-button answer.
- #1285 (c8420caae, held): after 0.4.7 is published, FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Queued, no spec: research reads served only by the claiming device's own link (extension-socket.ts:168 linkFor); flaky test people/research-people.test.ts "retries dead orders on a later day" (cause in PERSON-GOOGLE-STOP-audit1.md on unit/AUDIT-PERSON-GOOGLE-STOP-1); Inbox thread paging repeats a message when timestamps have microseconds.
- Onboarding proof = ST1-ST8 in Intrnv3/.planning/RO-WALK-1222.md. intrn 3 finished its student tests today; results not read yet.
- Before any Intrn merge: `~/.claude/tools/intrn-runner-roll.sh --login-open` prints clear, and message intrn 3 and intrn 4 (web merges restart the worker too).
- Lanes: intrn 4 = WALK-*, intrn 3 = onboarding tests, intrn 2 = meeting helper + calendar, cntrl db = central units.


## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
