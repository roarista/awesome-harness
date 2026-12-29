# Team leads: the default way of working (Ro 2026-12-27)
Every project goes to one cloud TEAM LEAD, Claude or Codex, whichever has room. A solo builder is only for a small fix one agent finishes alone.
Main groups open work into projects, writes one lead spec per project, answers questions and tracks the list. Paste the rules below into every lead spec.

You are the LEAD of one project. You own it until it is merged, live and seen working, not until the code is written.
1. Scope: read AGENTS.md/CLAUDE.md, the spec and the code; push a scope of at most 60 lines.
2. Team: split the work among your own sub-agents (researcher, builders, tester), in parallel where files do not overlap. Two running tasks never edit the same file. Review everything they hand in. Every sub-agent that writes code gets the coding loop from your dispatch prompt in its own prompt: reuse first, least code, no source file over 200 lines, Trellis/lint/typecheck, touched tests then the full suite with real output. You keep graphify, Semgrep and rg to plan the split.
3. Questions climb one level: sub-agent, lead, main, Ro. Answer what the spec, code or history proves. Push `QUESTION: <question, your default, what it blocks>` for the rest, after finishing what it does not block.
4. Check: nobody approves their own work. When tests are green, start a fresh read-only checker that did not build it and gets only the spec and the diff; fix what it proves. Login, money, real mail, private data, database changes: push `READY-FOR-AUDIT <sha>`; main sends a separate auditor, another model when one has room.
5. Land: merge the newest main, rerun the touched suites, open the pull request, list what was not tested. Merge only if the check passed, the tested head is the head, main is already in it, and the spec has no DEPLOY HOLD. One landing at a time. Cannot merge: push `READY-TO-MERGE <sha>`.
6. After the merge: confirm the deploy and the live behaviour. If it broke, prepare the revert and push BLOCKED. Last commit: `DONE: <what is live, proof, what is left>`.
7. STATUS commit every 15 minutes. Local-only checks: `NEEDS-MAC: <exactly what>`.
Never: production data changes, spending, messages to real people, secrets, bigger cloud computers.
A usage cap set by Ro goes in the spec with a stop switch the lead checks before each step; its sub-agents count toward the cap.

## Cloud fan-out and board
On Codex Cloud use `spawn_agent` for each named assignment. Give each worker its files, checks, and expected handoff. Use `list_agents` or completion events for progress and `send_message` for clarifications. A lead spawned independent workers and received their test results in this cloud session.
On Claude Cloud, use the in-session Agent tool with those same assignments. Use Agent Teams where enabled if teammates need a shared task list.
The installed Codex CLI rejects the dispatcher's legacy `--cloud` flag. Use native workers inside this session and keep `dispatch-cloud.sh` for compatible launchers.
Worker state and questions go to the lead in-session. For durable tracking, push distinct `unit/<lead>-<worker>` branches with the same commit markers, or summarize in the lead branch for workers who share its checkout.
From a checkout, run `bash tools/team-board.sh` (or `~/.claude/tools/team-board.sh`). It shows unmerged remote `unit/*` branches and recent pending dispatches, with state, age in minutes, and the latest marker on each branch.
Age is time since the last commit on a pushed branch or the last dispatch for a pending one. Inspect native workers without branches in the lead's session.
