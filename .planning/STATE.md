# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-26 22:37Z (newest; wins over the lines below): DEPLOY HOLD LIFTED (Ro 22:31Z in intrn 4: "you can keep merging and run the full tests either way"). Told intrn 2, 3, 4. Order: #1711 at 1f2db0c25 (intrn 3) > #1650 at 9a18462cd (intrn 4) > LAND-RESUME-6 at 2b2c7ba41 (intrn 2) > HOME-ONCE (intrn 4) > READY-OPENS > PLACE-FOLLOW-3 > our UI group.
  23:27Z: #1711 MERGED d96f04f17 (23:19Z), worker and web live 23:27Z; not looked at on prod by us.
  CLEARED: UI-A-APPLICATION c44df6cbf, UI-A-APPROVALS 873e96cfa (read by hand), UI-LOOK-4 523d50b0f (audit 1 PASS WITH FIXES, fix = CHAT-WORKPLACE), UI-LOOK-6 848664fa7 (fix after audit 1 read: test only). Browser specs + screenshots run at landing.
  IN THE CLOUD: UI-A-CONVERSATION 3e14b2684 READY (refresh on 873e96cfa), audit 3 sent (unit/AUDIT-UI-A-CONVERSATION-3), CHAT-NEW-ROLES 5f05f38c0 CLEARED (fix after audit 1 read; merges clean into CHAT-WORKPLACE), CHAT-NEW-ROLES-2 6bf1fc7fe READY (worker part, holds the fence fix; audit 1 sent 23:27Z; lands a day after part 1 is live). CHAT-WORKPLACE 434b8da0f CLEARED (code read; its BLOCKED was 3 route-guard timeouts in the cloud, no import changed: run route-guard at landing); lands with CHAT-NEW-ROLES.
  LANDING NOTE: UI-LOOK-6 conflicts with main's squash of #1713 in first-run/page.tsx, blocked.test.tsx, company-logo.tsx, company-logo-look.test.tsx: take the unit's side, main had not changed them (audit 1 proof, main 5459682fd).
  SPEC TO WRITE: 150-character draft name is cut on the first results page (first-results-view.tsx:40,47, older than us).
- 12-26 21:22Z ROLE: this chat runs the Intrn UI work and the merge order. Every item of Ro's lists: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-LIST-STATUS-1226.md (update on change). Unit detail: UI-TRACK-1226.md section 0 there.
- LIVE: #1713 (26b7baac8), #1706 (5459682fd = main, web + worker, boxes need no roll), extension 0.4.8 in the Chrome store (Google serves it, checked 21:10Z).
- DEPLOY HOLD since 21:11Z, set by me, told intrn 2, 3, 4: Ro signs up with a NEW ACCOUNT on prod (first real payment since #1706; told: do not pay twice, send time + screenshot to us, intrn 3 looks at once). Lift it when Ro says setup is finished: write intrn 3 "merge #1711 at 1f2db0c25" (tested: web 888, guards 248, browser 23 of 23), and tell intrn 2 + 4.
- MERGE ORDER (one at a time, each on the newest main, the one before live first): #1711 (intrn 3) > LAND-RESUME-6 (intrn 2, testing) > HOME-ONCE (intrn 4, migration 0561) > READY-OPENS (intrn 3, apply-park.ts diff to intrn 2) > PLACE-FOLLOW-3 (intrn 2, testing) > our UI group: FIX-FIRST-CARDS a894ec4ed, then Approvals (diff to intrn 2), Conversation, Profile, Resume, GPA (diff to intrn 2), SMALL-TRUTHS, UI-LOOK-4, UI-LOOK-6, Application. UNREAD-CARD-WORDS (intrn 4, PR #1650, 9a18462cd ready) after #1711; it touches worker/src/apply, so intrn 2 says whether it may go before LAND-RESUME-6; full suites run at its turn. HOME-ONCE keeps 0561 (the migrator goes by name, a lower number still runs) unless it overlaps 0562. A ready later one may go before an unready earlier one, except worker/src/apply waits for LAND-RESUME-6.
- MERGE HOW: head to intrn 2, tk/merge-pr.sh <pr> <branch> <tested-head> "<subject>", tk/watchlive.sh in background, look on prod (tk/zz-live.mjs <outdir>), sha to intrn 2 + 3. Scripts in ~/.claude/tools/flow. Full browser + security run: tk/t5-browser-security.sh <branch> (20 min, one local suite at a time); one spec: tk/one-spec.sh <ref> <spec>.
- CLEARED: UI-B-RESUME a3eda5837, SMALL-TRUTHS-1226 d33549a70, FIX-FIRST-CARDS a894ec4ed, UI-B-PROFILE e21913691, FIX-GPA-DEFAULT 45d8ae070.
- BUILDING (cloud): UI-LOOK-4 (without "Find me more"), UI-LOOK-6 (greeting passes NULL for a 0 count), UI-A-APPLICATION (audit 4: declined page said the resume is sent; empty label hid the answer form), UI-A-APPROVALS (audit 4: LinkedIn labelled Email, 17 vs 16). At READY: read the diff, fix check with flow/ui-audit.sh <UNIT> <round> "<focus>" or by hand when small. UI-LOOK-4 and UI-LOOK-6 have had NO audit yet. UI-A-CONVERSATION needs a refresh after UI-A-APPROVALS.
- NEXT TO SEND: CHAT-NEW-ROLES (spec in Intrnv3/.planning/units, base unit/UI-LOOK-4 at READY; web first, worker part held a day): flow/ui-go.sh CHAT-NEW-ROLES origin/unit/UI-LOOK-4.
- SPECS TO WRITE: (a) old live hint opens in the next call when a call was left without Stop (cursor owned per call id; first try dropped, audit SMALL-TRUTHS-1); (b) day above an older chat's first message, after FIX-FIRST-CARDS; (c) skill match on the role page (needs a stored result); (d) company size filter (count size_bucket on prod first).
- Answer a builder: flow/ui-answer.sh <UNIT> "<commit words>" < text (appends to the spec, pushes, re-sends). Wait: cloud-wait.sh -C ~/Downloads/Intrnv3 unit/<U>. New unit: flow/ui-go.sh.
- NOT SEEN ON PROD YET: the signed-in screens of #1713 (logos, bullet lists, setup) and the paid step of #1706. Ro's test covers the paid step.
- GPT only (Ro 12-26): builders Codex Sol 6.2, audits Astra 6.3, low, cloud, up to 10. No new Claude subagents. Cloud has no Chromium.
- "HUD" = the startup hud.ai; Ro's application SENT once and confirmed 12-26. Explain names to Ro in plain words. Ro 12-26: "the UI changes are good".
- Ro 12-26: SerpApi not renewed, no free-search tests, product first. FIX-OUTAGE-NOT-COUNTED parked (audit 2 PASS WITH FIXES: return time in the browser's zone).
- Every fault Ro names goes to the table at the end of RO-WALK-1225.md at once, then flow/ui-notes.sh.
- Left out, no stored data: skill match, "why it fits" line, company LinkedIn, "page 2 of 3". Never fake them.
- Ro's other 8 applications (Trajectory 90903b9f, Happyrobot f283ef8d + cc0645c2, then formic 022dde47 + d98158c9, then the 3 visible Nvidia cards "Not prepared"): press only "Prepare again", after the new resume is in and intrn 2 says unit/RESUME-REWRITE-FREE is live and one real tailored PDF was opened. Tell intrn 3 when each group is pressed. Pareto Labs is closed.
- PROPOSAL waiting for Ro: Intrn drafts "Why us" answers from resume + posting, the student edits or approves.
- 0.4.8 is in the store, so #1285 (c8420caae, held) can get FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Store rule (f2 + intrn 4): NEVER make or upload a 0.4.9 zip. Next is 0.4.10 (Lever #1507 + Greenhouse #1563), only after f2 or intrn 4 writes all three: both PRs live, box roll fail=0 on every box, server runner version check live. Texts from STORE-LISTING.md in #1563.
- F5/F16 windows on top: Ro tests on 0.4.8. Still there: write a unit; gone: close.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
