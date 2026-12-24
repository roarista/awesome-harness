# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-24 07:05Z flow mgr Intrn, one hourly cron (:17). Claude for everything, no Codex. Nothing of mine is building; merge hold is over.
- #1340 phone scroll live (fc16b825d), prod swipe check passed at iPhone size. Ro asked to try a real iPhone, no answer yet. If the opening video stutters: WebKit can skip mom-phone.mp4 for the 1.3 MB mom.mp4 (known, unfixed).
- 12-24 11:10Z Extension 0.4.7 READY FOR RO TO UPLOAD: /Users/rodrigoarista/Downloads/intrn-store-0.4.7/intrn-extension-0.4.7.zip, built from main da354bfff (#1405), sha256 57b6e2f5..., tests 277+6 pass; texts in STORE-TEXTS-0.4.7.md there. Old zip is in ~/Downloads/intrn-store-OLD-do-not-upload/. Never upload 0.4.6. Store served 0.4.3 at last check.
- Consent + privacy line: Ro said ok 12-24 06:08Z (intrn 4 chat), merged #1397 e4f18b8b1; STORE-LISTING.md fixed in the same PR.
- WALK-FILL-AGREE live 12-24 11:02Z: students press "I agree" once on intrn.dev, no toolbar click. intrn 3 and 4 told the zip is made.
- Ashby Submit by Intrn comes with 0.4.8 (WALK-ASHBY-SEND, intrn 4); the scripting store text changes then.
- When the store serves 0.4.7: message intrn 4 (it checks one approved Ashby fill without Submit), then #1285 (c8420caae, held) FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- 12-24 15:30Z Extension 0.4.8 TEST zip REBUILT from main f36eb1d51 (#1460 fixed the refused tabs): ~/Downloads/intrn-store-0.4.8-TEST/, sha256 6376146b.... On this Mac 0 of 120 tabs refused, unit 350/350; blank-tab.e2e.test.mjs as committed times out here (load too heavy, intrn 4 told). 0.4.7->0.4.8 with real zips + browser restart keeps pairing and consent (.artifacts/agent-reports/ext-update-test.mjs). Update while Chrome stays open: 3 of 3 pass (ext-live-update-test.mjs, fake pairing, not store-delivered, no application open). intrn 4 will send a BLANK-TAB-TEST sha: run that test once on this Mac before it merges. NOT for upload until: store serves 0.4.7, a store-delivered update on a really linked Chrome, Google signed-in check, one real Ashby application (intrn 4 asks Ro). Rename the zip without TEST only then. f2 told; 0.4.9 = Lever. Store id gocnpdbaneamkcopehbemndlkimjblgb.
- Do NOT rebuild the 0.4.7 zip when apps/extension changes on main: later changes (#1404, OWN-TAB, ASHBY-SEND) are 0.4.8.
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
