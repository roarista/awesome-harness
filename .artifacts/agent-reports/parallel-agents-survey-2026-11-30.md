# Parallel coding-agent orchestration survey (2026-11-30)
Retrieved via `gh search repos` / `gh repo view` / `gh api repos/.../readme` on 2026-11-30. Only retrieved items are cited. UNKNOWN = not retrieved.

## Candidates (max 10, retrieved)
1. anthropics/claude-code-action — https://github.com/anthropics/claude-code-action — 10144★ — updated 2026-12-01 (search metadata) — Claude Code run inside a GitHub Action, triggered by @claude mentions, issue assignment, or labels/prompts — Simpler than a custom queue if GitHub issues are the task store. Subscription: NO per README — quickstart is "only available for direct Anthropic API users"; auth is API key / Bedrock / Vertex / Foundry.
2. smtg-ai/claude-squad — https://github.com/smtg-ai/claude-squad — 8894★ — pushed 2026-11-13 — terminal manager running many Claude Code / Codex / Aider sessions, each in its own git worktree — Local-only; drops the cloud VM idea entirely. Subscription: likely yes (uses the local CLI login; not verified).
3. BloopAI/vibe-kanban — https://github.com/BloopAI/vibe-kanban — 28866★ — pushed 2026-11-30 — kanban issues assigned to coding-agent workspaces (worktrees), with optional self-hosted cloud/remote API — Matches "task state outside transcripts" natively (board = state). Subscription: UNKNOWN.
4. stravu/crystal — https://github.com/stravu/crystal — 3128★ — pushed 2026-02-26 (README says now Nimbalyst) — parallel Codex/Claude sessions in separate git worktrees, compare outputs side by side — Compare-approaches pattern is useful for cross-family audit. Subscription: UNKNOWN. Stale-ish.
5. kibitzsh/kibitz — https://github.com/kibitzsh/kibitz — 491★ — updated 2026-11-22 — real-time decoded feed of multiple Claude Code / Codex sessions — Observability layer only; no task queue. Subscription: UNKNOWN.
6. claude-did-this/claude-hub — https://github.com/claude-did-this/claude-hub — 489★ — updated 2026-11-25 — ARCHIVED; @mentions in issues/PRs drive Claude Code — Superseded by claude-code-action per its own README. Do not adopt.
7. max-sixty/worktrunk — https://github.com/max-sixty/worktrunk — 12858★ — updated 2026-12-01 — technique UNKNOWN (only search metadata retrieved).
8. generalaction/emdash — https://github.com/generalaction/emdash — 6324★ — updated 2026-12-01 — technique UNKNOWN (only search metadata retrieved).
9. automazeio/ccpm — https://github.com/automazeio/ccpm — 8477★ — updated 2026-11-30 — technique UNKNOWN (name suggests project management for Claude Code; not read).
10. sno-ai/sno-station — https://github.com/sno-ai/sno-station — 1027★ — updated 2026-11-30 — technique UNKNOWN (appeared in claude-squad topic search; not read).

Not found: uzi (`kadet/uzi` does not resolve), Sculptor, Conductor, T3 Code / Isaac Dyor "software factory" — no retrieval attempted beyond name lookups, so UNKNOWN. Claude Code cloud/web session internals: no public repo; UNKNOWN beyond Ro's plan. Multi-word `gh search repos` queries returned empty results; name-based queries worked.

## Caveat
Search metadata shows timestamps dated 2026-12-01, one day after the stated date (2026-11-30). Reported as returned; not reconciled.

## Plan comparison (docs/plans/2026-11-30-cloud-builders.md)
- Ro's plan builds `tools/dispatch-cloud.sh` (U3) plus file-based spec/receipt state. vibe-kanban (4) covers board state; claude-squad (2) covers local parallel worktrees with no build step.
- claude-code-action (1) is the "GitHub issues as queue + label trigger" pattern, but it is API-billed per its README, so it fails the subscription constraint. Do not adopt it for Max quota.

## Top 3 techniques to adopt
1. Git worktree per unit, one agent per worktree (claude-squad, crystal). Isolation without cloud VMs; works on subscription locally.
2. Kanban/board as the task store, with the agent workspace attached to each card (vibe-kanban). Matches "state outside transcripts" without writing a queue.
3. Side-by-side comparison of two agents' outputs on the same unit (crystal). Gives the cross-family audit a concrete input.

## Drop from Ro's plan (simpler public approach exists)
- Drop: hand-built dispatch-cloud.sh (U3) if a board or worktree tool is used for dispatch.
- Drop, conditional: GitHub issues + claude-code-action label trigger as the queue. Simpler, but API-billed; keep only if Ro accepts API cost.
- Keep: spec-lock sha and verify receipts (U1, U2). No public repo above replaces them; they are not confirmed by any candidate.
