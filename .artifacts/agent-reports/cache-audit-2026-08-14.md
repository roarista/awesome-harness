# Claude usage/cache audit — 2026-08-14

## Verdict

The rapid plan consumption is real, but the evidence does **not** point to the three interactive windows or the trimmed repo instructions as the primary cause. `virality-pipeline` is actively launching a high-volume batch of independent `claude -p` image/text-analysis processes. At the audit snapshot there were 17 live `claude -p` processes and 6 `~/.claude/tools/l0.py` workers. The Virality Claude project directory gained 407 JSONL sessions in 5 minutes, 748 in 15 minutes, 1,278 in 30 minutes, and 1,797 in 60 minutes.

Those subprocess calls use Claude Opus 5 in many cases. A 50-call recent sample averaged about 23,809 input-context tokens per call: 12,922 cache-creation, 10,886 cache-read, and ~1 uncached input token, plus 916 output tokens. Even with caching functioning, hundreds or thousands of independent Opus requests create enormous metered usage. At the measured creation rate, the sample implies tens of millions of processed input tokens per hour; exact plan-unit conversion is controlled by Anthropic and cannot be reconstructed from local logs.

## Cache behavior

Caching is present, not absent: recent batch calls show both nonzero `cache_creation_input_tokens` and `cache_read_input_tokens`. In the sample, roughly 46% of the input context was read from cache and 54% was newly written to cache. This is plausible rather than proof of a platform cache defect. Every separate `claude -p` call contains changing images, captions, prompts, and potentially changing prefix/tool state; only stable matching prefixes can be cache hits. Cache reads reduce per-call cost, but they do not make 1,000+ requests free, and cache creation/read tokens may still count toward Claude plan limits under Anthropic's metering.

All three repos' local settings correctly show `enableAllProjectMcpServers: false` and `enabledMcpjsonServers: []`. Therefore RepoWise/project MCP exposure is not the immediate cause. Global hooks still exist, including SessionStart, but the dominant evidence is the batch subprocess fan-out, not a large repo Markdown reinjection.

## Why “current session 95%” and “all models 27%” can coexist

These are different meters:

- The current-session percentage is the active conversation's context-window occupancy. It can approach 95% when a long transcript is resumed/forked or after many tool results, regardless of weekly/plan allowance.
- The all-model percentage is account-level rolling usage across sessions and subprocesses.
- The currently running Intrn and Vividlist processes explicitly use `--fork-session --resume ...`, so they inherit prior transcript context rather than starting truly blank. That readily explains a nearly full current context soon after opening the UI.
- The Virality batch creates hundreds of independent sessions whose usage accumulates in the account meter but is mostly invisible inside the three interactive windows.

The large older Intrn and Vividlist JSONL files are resumed sessions dating from August 4 and contain thousands of historical model/tool events. Their raw aggregate token sums should not be interpreted as today's usage, but forking them does explain immediate context-window pressure.

## Session count and immediate action

The user opened three interactive sessions, but Claude recorded approximately 1,797 Virality top-level JSONL sessions in the last hour alone. The high-volume processes visibly execute prompts such as “Analyze these post images...” and comment-routing/mining tasks. This is the material difference from the older “three sessions cost ~5%” workflow.

Recommended immediate action: pause or stop the Virality batch/job that owns `l0.py` and the `claude -p` workers before doing more interactive work. Do not kill processes blindly from this audit; resolve the owning terminal/job first. Then wait for the account meter to settle and open genuinely new sessions without resume/fork to compare. For batch work, use a bounded concurrency cap, explicit request budget, cheaper model where adequate, and a persistent/batched API design instead of one full Claude Code subprocess per small image/comment unit.

## Confidence and limitations

High confidence that background Virality subprocess volume is the main local cause. High confidence that prompt caching is operating. Medium confidence on how Anthropic converts cached tokens/model calls into the displayed plan percentage because local logs do not expose the subscription metering formula. No evidence from this audit proves Anthropic recently changed the quota formula; that possibility requires Anthropic billing/status documentation or support confirmation.
