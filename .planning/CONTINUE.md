Keep going: resume from .planning/STATE.md Active Resume Point.
NORTH STAR: everything on Ro's list coded, audited, live and seen on prod; nothing lost. Teams always, Codex cloud Sol 6.2 low.
NEXT: units DECLINED-NOWHERE, TEAM-SPEED (Mac gate), TEAM-ROLES-JOBS (fix 1), AUDIT-TEAM-CHAT-SCREENS-1, TEAM-APPLICATIONS, TEAM-ANSWERS. READY: separate Codex audit (unit.sh), Mac gate one at a time, merge, live look. After TEAM-APPLICATIONS is live: "Prepare again" on Ro's 8 applications.
OPEN DECISIONS (Ro): "major" on free search; 12-12 ideas (columns, one approval at a time, bubbles); slow payment line; almost empty resume; Google sign-in; extension upload later
POINTERS: Intrnv3/.planning/MASTER-LIST.md sections 1a, 3c; ml intrn-flow
BOARD 12-28 08:47Z
- LIVE: #1733 resume, #1734 speed, #1735 Roles filters + chat. MERGED #1736 (14869418ac) people and email + declined never mailed + pay button; deploy watched; revert ready ba1df66832. Then look on prod: people per company, emails, errors.
- DECLINE-AFTER-MERGE sent 08:47Z (0578): merged jobs, live fault, rare.
- TEAM-APPLICATIONS ff9ab4b617: AUDIT-3 (sending) closed so far, AUDIT-4 found the button offered when the worker refuses. DECISION: deploy order is worker, boxes, web, so mixed-version cases do not block. Fix only button/words, merge main, tk/land.sh, merge, wait for worker + boxes + web, then Prepare again on Ro's 8 (never approve or send).
- TEAM-ANSWERS a2c99ce275: after APPLICATIONS is live, merge main (4 conflicts), audit 3, gate.
- JOB-IDENTITY fix 1 running (new rule only adds).
- NEXT PROJECTS: 3b people items (SHORT-LAST-NAME, FOLLOWUP-SAME-CHAT, LIKELY-LABEL, GOOGLE-JOBS-US), extension 0.4.10 with TABS-10, CHAT-NEW-ROLES-2 (from 10:44Z), batching on one test box.
- TRELLIS limit doubled in ~/tools/trellis (not committed); repo baseline.json to renew; read "trellis index" (limit 52).
Tools: ~/.claude/jobs/be10d9dd/tmp/{unit.sh,mm.sh,watch-codex.sh,lggate.sh}
08:50Z: #1736 build ran out of memory on Render; #1737 (c0b893d6db, compiler 4 GB) merged, deploy watched. JOB-IDENTITY 368f7161bd in audit 2.
08:55Z: #1736 + #1737 LIVE (c0b893d6db; worker, boxes, web). Starting counts: ~/.claude/jobs/be10d9dd/tmp/live1736-start.txt (rerun tmp/live1736.mjs with tk/prod-read.sh in the morning and compare).
09:11Z: TEAM-APPLICATIONS (tmp/ap.sha) in full Mac gate + AUDIT-5. Both green: PR, merge, watchlive, then Prepare again on Ro's 8. JOB-IDENTITY fix 2 and DECLINE-AFTER-MERGE finishing.
09:20Z: Mac gate of ee1f9e0ad8 found 15 web reds in Prepare again (router, words); fix 3 (web only) sent. Its worker part keeps running; after fix 3 rerun web + e2e only if nothing else changed.
TEAM-APPLICATIONS: after fix 3 is READY append tmp/apf4.txt (route guard, fact allowlist) if still red.
09:32Z: DECLINE-AFTER-MERGE cf56fc534e in audit 1; measure test:perf on the Mac against main (cloud: 2072 ms vs 1140 ms). JOB-IDENTITY audit 3: one HIGH so far (kept copy hidden behind a refused one). Third reject = land only the START guard part (commit 1), leave the Roles list as on main.
09:35Z: JOB-IDENTITY third REJECT: reduced to the START guard + build reuse (fix 3). SAME-JOB-TWICE on the Roles list stays open in MASTER-LIST.
09:47Z: JOB-IDENTITY a02941ce21 READY (START guard + build reuse only), goes into the next group with TEAM-APPLICATIONS or DECLINE-AFTER-MERGE. DECLINE-AFTER-MERGE audit 1 so far: lost timeline of a kept copy, slow decline lookup with 500 rules (9.7 s vs 2 s).
09:52Z: tmp/apf5.txt = next fix for TEAM-APPLICATIONS (final-click reason, card key, Trellis 53): append when fix 4 is READY. ask-less.spec.ts and catalog-fix3 are red on main too (ask-less: outdated since #1727, fix the test with 3b screens).
- 12-28 10:25Z NEXT: gate /tmp/tk-land-logs + audit unit/AUDIT-LAND-APPS-1228-1 on unit/LAND-APPS-1228 ede19d9c4e; both green = PR, merge-pr.sh, watchlive.sh, then "Prepare again" for the 8 (never send). DECLINE-AFTER-MERGE fix 1 still running; when READY small fix check, gate, land. TEAM-ANSWERS waits for LAND-APPS live.
- 12-28 10:32Z PR #1738 = LAND-APPS-1228 (audit PASS). DECLINE-AFTER-MERGE audit 2 PASS; stacked as unit/LAND-DECLINE-1228 2d2a5e02da. TEAM-ANSWERS FIX 3 merges on top of that; then audit 3; one gate for both. If ANSWERS is slow, land DECLINE alone.
- 12-28 10:58Z gate of ede19d9c4e green (worker 14426, web 5695, db 6210, security 821, e2e 17; only known reds) EXCEPT Trellis 53 > 52 (index 52.95; needs eroded mass <= 48,500). unit/SIMPLER-SCREENS splits big screen functions on top of it; when READY: read diff, gate web + db roles + e2e + Trellis only, merge as #1738 (push onto unit/LAND-APPS-1228).
- 12-28 11:50Z #1738 MERGED acc92f6490 (Prepare again + job identity + simpler screens, Trellis 52). Watching live. Then: "Prepare again" on the 8, never send. TEAM-ANSWERS aaabdbae47: audit 4 REJECT (About me draft lost on failed save), audit 3 pending with one HIGH (hidden attribute control can get an offer): send both as FIX 4. DECLINE-AFTER-MERGE audited, unit/LAND-DECLINE-1228 must take new main.
- 12-28 12:10Z acc92f6490 LIVE worker 11:51Z, web 11:54Z, boxes 11:55Z. "Prepare again" pressed on Trajectory (application 784b7521): works end to end, old card withdrawn, new approval waiting. FOUND: every tailored PDF resume since 12-26 fell back to the student's own file (tailor_fallback page_count, 45 of 45): our print is wider, 1 page becomes 2. unit/RESUME-KEEPS-ITS-PAGE (Codex) fixes it: own margin >=0.5in, type 10pt at least, gaps then widened. Rough sent to Ro (tmp/rr/filled10.pdf). DO NOT press the other 7 before it is live; then press all 8 again. Ids: tmp/ids.txt. formic d98158c9 has no application row.
- AUDIT-TEAM-ANSWERS-3 re-dispatched 12:10Z.
- 12-28 12:16Z DECLINE-AFTER-MERGE 9286bc47fe (main in it) in the full Mac gate, PR open.
- 12-28 12:33Z TEAM-ANSWERS audit 3 REJECT (third): suggestions removed by FIX 4, only About me stays; then one small audit. Todo: person-panel.test.tsx is red on every busy Mac gate, make it stable.
- 12-28 12:52Z DECLINE-AFTER-MERGE gate: real red voice-operations (closed Keep blocks role_closed note); FIX 2 sent. Everything else green (worker 14432, db 6215, e2e 26, Trellis 52). After READY: read diff, tiny check, land-part of outreach/outbox/schedule + db.
