# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-24 07:05Z flow mgr Intrn, one hourly cron (:17). Claude for everything, no Codex. Nothing of mine is building; merge hold is over.
- #1340 phone scroll live (fc16b825d), prod swipe check passed at iPhone size. Ro asked to try a real iPhone, no answer yet. If the opening video stutters: WebKit can skip mom-phone.mp4 for the 1.3 MB mom.mp4 (known, unfixed).
- Ro 12-24 ~15:20Z: SKIP 0.4.7, he uploads 0.4.8 when it is done. Never hand him 0.4.7 (put away in ~/Downloads/intrn-store-OLD-do-not-upload/skipped-0.4.7). Students go 0.4.3 -> 0.4.8; that update tested with Chrome open, 2 of 2 pass; they must press "I agree" once (intrn 3 and 4 told).
- Consent + privacy line: Ro said ok 12-24 06:08Z (intrn 4 chat), merged #1397 e4f18b8b1; STORE-LISTING.md fixed in the same PR.
- WALK-FILL-AGREE live 12-24 11:02Z: students press "I agree" once on intrn.dev, no toolbar click. intrn 3 and 4 told the zip is made.
- Ashby Submit by Intrn comes with 0.4.8 (WALK-ASHBY-SEND, intrn 4); the scripting store text changes then.
- When the store serves 0.4.8: message intrn 4 (it checks one approved Ashby fill without Submit), then #1285 (c8420caae, held) FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Store rule after 0.4.8 (f2 + intrn 4, 12-25): NEVER make or upload a 0.4.9 zip. Next is 0.4.10 (Lever + Greenhouse), only after f2 or intrn 4 writes all three: #1507 and #1563 live, box roll fail=0 on every box, server runner version check live. Why: an older box with the newer extension can show a refused application as sent. Permissions as in 0.4.8; texts from STORE-LISTING.md in #1563. 0.4.8 (Ashby) has the same gap only for boxes older than main 8fe3331d8; 12-25 all 6 boxes run main-1b555fb6e, so it does not hold. RIGHT BEFORE telling Ro to upload 0.4.8: last "done" line in ~/.intrn-roll/roll.log says fail=0 and no box or FLY_IMAGE went back to an older image.
- 12-24 15:30Z Extension 0.4.8 TEST zip REBUILT from main f36eb1d51 (#1460 fixed the refused tabs): ~/Downloads/intrn-store-0.4.8-NOT-YET/ (final zip + texts; when cleared rename the folder to intrn-store-0.4.8), sha256 6376146b.... On this Mac 0 of 120 tabs refused, unit 350/350; blank-tab.e2e.test.mjs as committed times out here (load too heavy, intrn 4 told). 0.4.7->0.4.8 with real zips + browser restart keeps pairing and consent (.artifacts/agent-reports/ext-update-test.mjs). Update while Chrome stays open: 3 of 3 pass (ext-live-update-test.mjs, fake pairing, not store-delivered, no application open). BLANK-TAB-TEST b1aaa1aeb: green 3 of 3 on this Mac, no product fault (slow, not stuck). intrn 3 passed it at f36eb1d51 (Google signed-in check skipped on purpose: nothing uses it yet). NOT for upload until ONE thing: the real approved Ashby application (Ro + intrn 4, loaded from ~/Downloads/intrn-0.4.8-try, leave that folder) goes through; check name/phone/email with Ro first (RESUME-CONTACT-SAFE, intrn 4, is fixing wrong contact details); if extension code differs from f36eb1d51, rebuild + retest. Rename the zip without TEST only then.  Store id gocnpdbaneamkcopehbemndlkimjblgb.
- 12-24 07:00Z TOP PRIORITY for Intrn: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-WALK-1224.md (owner intrn 3, units WALK4-*). WALK4-OWN-TAB ships with 0.4.8, does not hold 0.4.7. Offered intrn 3 build capacity; take an item only when it says so.
- Safe Browsing install warning: Google says new developers take "a few months" to be trusted, no way to apply (support.google.com/chrome_webstore/answer/2664769). Ro to check publisher identity verification.
- Queued, no spec: research reads served only by the claiming device's own link (extension-socket.ts:168 linkFor); flaky test people/research-people.test.ts "retries dead orders on a later day" (cause in PERSON-GOOGLE-STOP-audit1.md on unit/AUDIT-PERSON-GOOGLE-STOP-1); Inbox thread paging repeats a message when timestamps have microseconds.
- Onboarding round 1 results: Intrnv3/.artifacts/agent-reports/ST-ROUND-1.md; intrn 4 owns the fixes (WALK-*). Round 2 needs a signed-in Chrome for ST7.
- Before any Intrn merge: `~/.claude/tools/intrn-runner-roll.sh --login-open` prints clear, and message intrn 3 and intrn 4 (web merges restart the worker too).
- Lanes: intrn 4 = WALK-*, intrn 3 = onboarding tests, intrn 2 = meeting helper + calendar, cntrl db = central units. Each chat merges its own.


## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
