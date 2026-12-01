# Anthropic plan-usage policy audit — 2026-08-14

## Bottom line

The displayed percentages describe three different limits, not three measurements of the same session. A session can be near 95% of its five-hour allowance while the weekly all-model pool is around 27%; that is internally consistent. Three concurrent fresh Claude Code sessions can spend the same shared five-hour and weekly pools quickly, especially on Opus/high effort and especially when each cold start sends roughly 39k–47k input tokens before substantive work.

There is no evidence in the official documentation, current status page, or the available local diagnostics that Anthropic is secretly inflating token counts. There is also no public formula that converts raw/cache tokens into the consumer-plan progress bars, so the percentages cannot be independently reconstructed exactly. The correct conclusion is “plausible high consumption, requiring per-session evidence,” not “billing manipulation proved” or “everything is normal proved.”

## What each percentage means

- **Current session / 95%:** amount of the plan's shared five-hour session allowance consumed. This is a usage-quota window, not the model's context-window fullness and not one terminal's session alone. Claude surfaces share the allowance, and multiple active Claude Code terminals draw from it.
- **All models / 27%:** amount of the fixed weekly pool used across models and Claude surfaces. It does not reset when a new terminal starts or when the five-hour window resets.
- **Opus-only (when shown):** a separate weekly model-specific pool. Anthropic's June usage guide describes weekly bars for Opus and all other models, while its newer Max-plan page currently describes one all-model weekly limit. The UI is the source of truth for this account because Anthropic changes these limit categories over time.
- **Context percentage:** how full one conversation's working context is. It is separate from plan usage. `/context` diagnoses this; `/usage` diagnoses rate-limit bars.

Official basis: [Usage limit best practices](https://support.claude.com/en/articles/9797557-usage-limit-best-practices), [Max plan](https://support.claude.com/en/articles/11049741-what-is-the-max-plan), and [Claude Code cheatsheet](https://support.claude.com/en/articles/14553413-claude-code-cheatsheet).

## Why 20 minutes can consume most of a five-hour window

The five-hour limit is an allowance that resets on that cadence; it is not five hours of wall-clock entitlement. Anthropic says consumption depends on message length, current conversation length, tool use, model, effort, attachments, and artifacts. Opus uses meaningfully more quota than Sonnet, and higher effort consumes more. Every agent/model turn resends the conversation and loaded project context; parallel sessions therefore multiply consumption rather than sharing one free prompt.

The prior local measurements make this concrete: fresh starts were approximately 43,038 input tokens for Intrn, 47,340 for Vividlist, and 39,082 for Virality. Starting those three once is already about **129k aggregate input tokens** before normal tool turns, model output, retries, subagents, or subsequent context resends. That does not prove the exact 95% bar because Anthropic does not publish the quota conversion formula, but it makes the rise plausible. Opus/high effort can weight the same workload more heavily than older Sonnet-centered habits.

The allowance is also shared among claude.ai, Claude Desktop/Cowork, IDE integrations, and Claude Code. Activity elsewhere in the same five-hour or weekly period contributes. Official basis: [How usage and length limits work](https://support.claude.com/en/articles/11647753-how-do-usage-and-length-limits-work), [Use Claude Code with Pro or Max](https://support.claude.com/en/articles/11145838-use-claude-code-with-your-pro-or-max-plan), and [Models, usage, and limits](https://support.claude.com/en/articles/14552983-models-usage-and-limits-in-claude-code).

## Caching: what is and is not established

- Cache hits help. Anthropic says reused project content can avoid limit consumption, and similar prompts are partially cached.
- Claude Code applies prompt caching to `CLAUDE.md`; its first request is uncached, subsequent requests within roughly five minutes can be cheaper cache reads, and editing the content invalidates the cache.
- A cache hit does **not** remove content from the context window. Cached tokens still occupy working context, and API usage reports include `cache_read_input_tokens` separately.
- Starting three different repositories does not imply one shared cache hit: their project prefixes differ. Each cold session may create its own cache. Gaps, changed instructions, dynamic prefixes, model changes, or reordered content can reduce reuse.
- Official consumer-plan pages do not disclose the precise weighting of cache writes/reads in the session/weekly percentage. API price discounts cannot safely be treated as the plan-quota formula.

Official basis: [Claude context and caching](https://support.claude.com/en/articles/14553240-give-claude-context-claude-md-and-better-prompts), [usage best practices](https://support.claude.com/en/articles/9797557-usage-limit-best-practices), and [Anthropic API pricing](https://docs.anthropic.com/en/docs/about-claude/pricing).

## Policy/status changes relevant to the surprise

Anthropic's current Max page says plans have a five-hour session limit plus an all-model weekly limit, and explicitly reserves discretion for additional weekly, monthly, model, or feature caps. Exact allowances are not published and may vary/change. That opacity can make behavior feel discontinuous even when token telemetry is accurate.

The status page currently reports all systems operational. It records a resolved Claude Code web disruption today and recent elevated model errors, but no incident about usage metering or inflated quotas. Errors/retries could increase work in an affected client, but the status record does not establish that happened here: [Claude status](https://status.claude.com/).

## Minimum evidence needed to diagnose this account

For each of the three terminals, capture without doing more work:

1. `/usage` — screenshot the reset times and all bars.
2. `/status` and `/model` — record account/auth, exact model, and effort.
3. `/context` — record loaded context categories and total fullness.
4. `/cost` if it exposes token fields for this authentication mode; otherwise export the session JSON and total `input_tokens`, `cache_creation_input_tokens`, `cache_read_input_tokens`, and `output_tokens` by model.
5. Settings > Usage — compare the same reset timestamps; check claude.ai/Desktop/Cowork and background/cloud sessions.

Then stop two terminals and send one tiny turn in the remaining terminal. Compare the before/after `/usage` bar and its token record. Repeat once on Sonnet/medium. This gives an account-specific controlled comparison and distinguishes cold-start size, Opus/effort weighting, concurrent agents, retries, and a possible metering problem.

## Immediate operating recommendation

- Do not launch three Opus harness sessions simultaneously while diagnosing.
- Use Sonnet/medium for routine build/audit; reserve Opus for planning or genuinely hard decisions (`/model opusplan` is the documented pattern).
- Invoke `/awesomeharness` once, not per turn; avoid changing cached instruction files during a session.
- Use `/clear` between unrelated tasks and `/compact` only to continue the same task.
- If the controlled tiny-turn test moves the five-hour bar disproportionately despite strong cache reads, save screenshots/session IDs/reset times and file an Anthropic support ticket. That would be evidence of a metering or account issue; the current percentages alone are not.
