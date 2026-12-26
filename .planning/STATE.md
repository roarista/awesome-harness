# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-26 06:15Z Ro: this chat orchestrates the UI work through sub-agents; HUD step 5 is now intrn 2's, I touch nothing on it. Roughs-1225 all approved. Mine: F9 F10 F11 F12 F15 + approved screens missing in code. intrn 3: F1-F3, F6, F13, F14. intrn 4: F4, F7+F8. No merges until HUD is SENT.
- 12-26 06:00Z Ro's 12-25 fault list: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-WALK-1225.md (F1-F15, owners inside). Visual items wait for Ro's pick on roughs-1225/index.html beside it. 0.4.8 for Ro's own test only: load unpacked /Users/rodrigoarista/Downloads/intrn-0.4.8-try (same files as the held zip plus the id key).
- 12-26 05:20Z flow mgr Intrn, one hourly cron (:17, session only; re-create if gone). Claude for everything, no Codex. Nothing of mine is building.
- EXTENSION 0.4.8 waits for ONE thing: the first real approved Ashby application (41f1942b). 13 cards open, nothing uploaded, entered or sent. Packet good until 12-31 07:00Z.
- Ro typed to me 12-25: I may send it and anything else from Ro's account without another look (read as: the prepared job applications). I press Approve, only after intrn 4's go on the exact card and file.
- Order: OWN-WORDS live (done, #1638, 5d0fbd1f4, 05:13Z) -> LAND-OPEN-APP live (#1626, branch unit/LAND-OPEN-APP) -> intrn 2's check on a prod test student -> intrn 2's GO -> strict steps at the end of /Users/rodrigoarista/Downloads/jobs/profile/HUD-ANSWERS-1225.md (private: answers, stop rules, resume path; never copy into this public repo).
- Until that GO: no resume upload, no fact edit, no answers, never "Prepare again" on it. Both units live is not the GO.
- Ro tests intrn.dev with another account and sends a new fault list: write it to a new walk list in Intrnv3/.planning, split it over the chats, loop again.
- Ro's other 8 applications (Trajectory 90903b9f, Happyrobot f283ef8d + cc0645c2, then formic 022dde47 + d98158c9, then the 3 visible Nvidia cards "Not prepared"): press only "Prepare again", after HUD is sent, the new resume is in, and intrn 2 says unit/RESUME-REWRITE-FREE is live and one real tailored PDF was opened. Tell intrn 3 when each group is pressed. Pareto Labs is closed.
- After HUD went through (intrn 4 says so): (1) last "done" line in ~/.intrn-roll/roll.log says fail=0 and no box or FLY_IMAGE is older than main 8fe3331d8; (2) rename /Users/rodrigoarista/Downloads/intrn-store-0.4.8-NOT-YET to intrn-store-0.4.8; (3) tell Ro to upload the zip (main f36eb1d51, sha256 6376146b...) and paste the 3 texts in STORE-TEXTS-0.4.8.md. Rebuild only if a check finds a fault, and tell intrn 4 first.
- PROPOSAL waiting for Ro: Intrn drafts "Why us" answers from resume + posting, the student edits or approves. Not sent to a builder.
- Ro's walk list: rechecked on prod 12-25; fixes merged by intrn 2/3/4 the same day (#1584 #1589 #1590 #1601 to #1629). NOT looked at on prod by me since: role card descriptions, HUD as one card.
- When the store serves 0.4.8 (id gocnpdbaneamkcopehbemndlkimjblgb, still 0.4.3 on 12-25 18:24Z): tell intrn 3 and 4, then #1285 (c8420caae, held) FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Store rule after 0.4.8 (f2 + intrn 4): NEVER make or upload a 0.4.9 zip. Next is 0.4.10 (Lever #1507 + Greenhouse #1563), only after f2 or intrn 4 writes all three: both PRs live, box roll fail=0 on every box, server runner version check live. Texts from STORE-LISTING.md in #1563.
- Tested on 0.4.8, this Mac: 0 of 120 tabs refused, BLANK-TAB-TEST 3 of 3, 0.4.3->0.4.8 with Chrome open keeps the pairing (.artifacts/agent-reports/ext-live-update-043-test.mjs). NOT tested: store-delivered update on a linked Chrome, Google signed-in follow-up.
- Never hand Ro 0.4.7 (skipped, Ro 12-24) or 0.4.6; old zips are in ~/Downloads/intrn-store-OLD-do-not-upload/.
- RESUME-CONTACT-SAFE (#1491, wrong contact details from resumes) is on main; prod run not checked by me.
- 12-24 TOP PRIORITY for Intrn: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-WALK-1224.md (owner intrn 3, units WALK4-*).
- Ro still to do: phone check of intrn.dev (if the opening video stutters: WebKit can skip mom-phone.mp4 for the 1.3 MB mom.mp4, known, unfixed); publisher identity verified? (install warning goes away in "a few months", no way to apply).
- Queued, no spec: research reads served only by the claiming device's own link (extension-socket.ts:168 linkFor); flaky test people/research-people.test.ts "retries dead orders on a later day" (cause in PERSON-GOOGLE-STOP-audit1.md on unit/AUDIT-PERSON-GOOGLE-STOP-1); Inbox thread paging repeats a message when timestamps have microseconds.
- Onboarding round 1 results: Intrnv3/.artifacts/agent-reports/ST-ROUND-1.md; intrn 4 owns the fixes (WALK-*). Round 2 needs a signed-in Chrome for ST7.
- Before any Intrn merge: `~/.claude/tools/intrn-runner-roll.sh --login-open` prints clear, and message intrn 3 and intrn 4 (web merges restart the worker too).
- Lanes: intrn 4 = WALK-* + extension, intrn 3 = Ro's walk + onboarding tests, f2 = Lever/Greenhouse Submit, intrn 2 = meeting helper + calendar, cntrl db = central units. Each chat merges its own.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
