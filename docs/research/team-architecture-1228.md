# Team architecture research

Dates are UTC committer dates for default-branch heads. Fit assumes an existing subscription and a low-CPU Mac.

- [openai/codex](https://github.com/openai/codex) · [2026-12-28](https://github.com/openai/codex/commit/cfbdbdcc4a6308425c91e70d30fca332f1bdd530). A cloud lead spawns named child tasks. Listing, waiting and completion notifications expose state. Messages carry questions to the lead. Adopt native in-session delegation. [Handlers](https://github.com/openai/codex/tree/cfbdbdcc4a6308425c91e70d30fca332f1bdd530/codex-rs/core/src/tools/handlers/multi_agents_v2)
- [anthropics/claude-code](https://github.com/anthropics/claude-code) · [2026-12-28](https://github.com/anthropics/claude-code/commit/12dbc9f800729ae3a7abff9066b2093f37cad645). Agent Teams leads start named teammates via Agent. A shared task list tracks progress and blocked dependencies. Team messages carry findings and questions. Adopt explicit blocked dependencies. [Agent Teams](https://code.claude.com/docs/en/agent-teams)
- [wshobson/agents](https://github.com/wshobson/agents) · [2026-12-25](https://github.com/wshobson/agents/commit/6bd882757248cbe78282d8625b61fec169bf3045). The migration preset assigns a lead, two implementers and a reviewer through native Agent Teams. Tasks carry ownership and dependencies. The lead collects results and escalates blockers. Adopt a fresh reviewer after implementation. [Plugin](https://github.com/wshobson/agents/tree/6bd882757248cbe78282d8625b61fec169bf3045/plugins/agent-teams)
- [ruvnet/ruflo](https://github.com/ruvnet/ruflo) · [2026-12-22](https://github.com/ruvnet/ruflo/commit/497369ce8b090225285708bc6aaa2e2f89926465). The orchestrator starts a coordinator, which delegates through native Task. A hook records parent and depth in AgentDB. Summaries climb one level and the lead carries unresolved questions. Adopt bounded child tasks. NON-FIT for the full MCP and console server. [Nested subagents](https://github.com/ruvnet/ruflo/blob/497369ce8b090225285708bc6aaa2e2f89926465/plugins/ruflo-agent/skills/nested-subagents/SKILL.md)
- [steveyegge/gastown](https://github.com/steveyegge/gastown) · [2026-12-18](https://github.com/steveyegge/gastown/commit/c781c1204077a55db0f0a5413293d518ca69ee43). The Mayor coordinates rigs, and the Witness team-lead design maps work to polecat spawns and worktrees. Beads and convoys track work. Mail and `gt escalate` route blockers up. Adopt one view of age and escalations. NON-FIT for the full runtime with a Dolt server and long-lived processes. [Witness design](https://github.com/steveyegge/gastown/blob/c781c1204077a55db0f0a5413293d518ca69ee43/docs/design/witness-at-team-lead.md)
- [Yeachan-Heo/oh-my-claudecode](https://github.com/Yeachan-Heo/oh-my-claudecode) · [2026-12-28](https://github.com/Yeachan-Heo/oh-my-claudecode/commit/64b4d84ff4f62b68307b01fa052d7dee4002e7d5). Autopilot hands execution to Team, whose lead starts named Agent teammates or authenticated CLI workers. Tasks and phases track progress. Worker messages and blocker notes reach the lead. Adopt a terminal handoff with test evidence. The native route uses the subscription. [Team skill](https://github.com/Yeachan-Heo/oh-my-claudecode/blob/64b4d84ff4f62b68307b01fa052d7dee4002e7d5/skills/team/SKILL.md)

## Cross-session chatter

- No Claude or Codex transcript JSONL files were available in the standard session directories.
- The tracked hooks and tools contain no `cc-socks` sender, including their reachable history.
- The session checkpoint writes a local handoff, and the subagent hook supplies rules at launch.
- Neither hook sends cross-session socket messages, so this checkout offers no measurable socket turns to batch.
- Skip a digest until a transcript sample or the socket hook shows repeated turns that batching would remove.

## Ranked ideas to adopt

1. Use named in-session workers with disjoint ownership and send evidence or questions to the lead.
2. Show branch age and the latest escalation or completion together through dispatch status.
3. Give a fresh read-only reviewer the spec and diff after workers finish.
