# BROWSER-VIA-SUBAGENTS scope (flow mgr 12-17; source .artifacts/agent-reports/intrn3-browser-paths-map-audit.md)
Rule (Ro 12-15/16/17): every browser task except meeting helper runs as a worker-driven sub-agent in the student's Chrome (extension), headless; never inline in the main loop, never server fetch, never triggered by student prompt wording. Live: research.run (#1033/#1034).
33 paths mapped: 0 YES (besides research.run), 8 PARTIAL, 20 NO (inline or server), 5 UNBUILT.

Lanes (one builder unit each, in this order):
B1 WORKER-RULE: worker system prompt + one dispatcher: every browser need -> ext sub-agent order (reuse research.run order path). VERIFY with a plain student message.
B2 APPLY: questions fetch, form read/fill/review, human-wait/CAPTCHA handoff, submit -> one apply sub-agent kind in student Chrome (rows 33-38).
B3 LINKEDIN: job search/detail, people search, profile confirm, inbox sync, connect/message/withdraw, recovery (rows 26-32) -> LinkedIn sub-agent kinds on ext.
B4 PEOPLE+EMAIL: people.find, X-ray search, native search, person.research, people.card, email lookup (rows 12-18) -> ext sub-agents.
B5 JOBS+COMPANY: company research/tagging/pages, free-run discovery, Google Jobs, web.job_search (unbuilt), job-board polling, lists, posting.fetch (rows 9-11,19-25).
B6 CHAT read_page fallback (row 8): drop server fallback; ext only.
Keep as-is: Chrome setup/login, extension install (rows 39-40) - they ARE the student's browser.
Open for Ro: SerpApi Google Jobs feed and server ATS polling are cheap/fast server feeds - move them to student Chrome too, or allow as exception?
