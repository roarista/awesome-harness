# Claude usage census — 2026-08-14

Snapshot taken at approximately 12:50 PDT from `~/.claude/projects/**/*.jsonl`. An execution is one paid Claude transcript file (root or `agent-*`) with at least one nonzero assistant usage record. Usage records were deduplicated by transcript UUID. Counts can continue increasing while the Virality pipeline is running.

## Finding

This is not primarily three interactive sessions, `/awesomeharness`, or failed caching. The Virality pipeline launched a very large number of standalone `claude -p` processes for individual text/image classification and extraction jobs. Each standalone process loaded the Claude Code harness again. The image-analysis calls commonly created roughly 40k–60k cache tokens and read roughly 32k–40k cached tokens per process. Multiplying that fixed overhead across more than 1,500 paid root executions explains the sudden plan depletion.

Caching is working: 60.7% of processed input tokens today were cache reads. But cache reads are not free, and the pipeline's one-process-per-item design repeatedly pays cache creation/read overhead. A healthy cache cannot make ~1,600 fresh Claude Code processes cheap.

## Census

Token columns are raw transcript counters, not Anthropic's plan-weighted billing units.

| Window | Paid executions | Root | Subagents | Assistant calls | Direct input | Cache creation | Cache read | Output | Total processed input |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Last 30 minutes | 991 | 986 | 5 | 2,747 | 5,828 | 47,601,861 | 83,710,416 | 3,284,862 | 131,318,105 |
| Last 2 hours | 1,584 | 1,577 | 7 | 4,113 | 8,545 | 80,236,283 | 124,167,420 | 5,328,071 | 204,412,248 |
| Today | 1,584 | 1,577 | 7 | 4,113 | 8,545 | 80,236,283 | 124,167,420 | 5,328,071 | 204,412,248 |

The day and two-hour rows match because all paid activity found today began within the last two hours. Counts exclude 316 zero-token `<synthetic>` transcript records seen in the earlier snapshot.

## Attribution (today snapshot)

By repository, the overwhelming source was `virality-pipeline`: the earlier 12:45 snapshot showed 1,816 transcript executions including synthetic records and 3,496 assistant records, consuming 73,029,753 cache-creation tokens, 87,915,124 cache-read tokens, and 4,990,791 output tokens. Intrn had 7 executions; Vividlist had 3; temporary preview work had 62. The later paid-only census rose further while the pipeline continued.

By model in the 12:45 snapshot:

- Claude Opus 5: 75,055,066 cache-creation, 115,430,888 cache-read, 5,109,969 output tokens.
- Claude Opus 4.8: 4,790,453 cache-creation, 5,519,948 cache-read, 188,696 output tokens.
- Claude Haiku 4.5: 321,751 cache-creation, 3,130,098 cache-read, 28,042 output tokens.
- Claude Sonnet 5: 69,013 cache-creation, 86,486 cache-read, 1,364 output tokens.

Subagents were not the main cost: only 7 paid subagent executions appeared today. In the 12:45 snapshot they accounted for 475,282 cache-creation, 3,409,111 cache-read, and 34,808 output tokens, versus root executions at 79,761,001 cache-creation, 120,758,309 cache-read, and 5,293,263 output tokens.

## Highest-cost interactive/root transcripts (12:45 snapshot)

Processed input means direct + cache creation + cache read.

1. Virality `4b973328-58f8-43c7-ae36-da614ac33a21`: 23,043,099 processed input across 95 assistant calls.
2. Intrn `57ef195f-6442-4986-ad88-ac5c653f6d73`: 12,106,420 across 124 calls.
3. Vividlist `52d0ff3b-356c-40aa-b5a4-c26a5c1a0157`: 11,663,187 across 43 calls.
4. Intrn `3b55b661-b1ea-4230-8da4-d6e996d726e2`: 7,127,596 across 46 calls.
5. Virality `0292d652-dff8-4b87-8c74-aef9ad235300`: 4,286,226 across 17 calls.

These large interactive sessions matter, but they are smaller than the aggregate fan-out of standalone Virality inference sessions.

## Evidence of pipeline fan-out

Live process inspection caught commands shaped like:

- `claude -p --output-format json Mine these real audience comments ...`
- per-comment semantic routing prompts
- per-account image-analysis prompts using temporary image files
- short creative-mechanism labeling prompts

The Virality transcript directory gained roughly 1,282 JSONL files within a 30-minute observation. Many image calls had unique temporary-file prompts, which prevents the item-specific prompt body from being reused even when the base harness is cached.

## Interpretation and immediate action

The 95% current-session indicator is plausible because individual long-running interactive sessions processed 7M–23M input tokens through repeated turns. The 27% all-model indicator is plausibly driven by roughly 204M raw processed input tokens in under two hours, mostly Opus 5. Exact conversion from raw transcript counters to plan percentage is controlled by Anthropic and is not locally observable, so this audit cannot prove whether Anthropic changed quota weighting.

Stop or pause the Virality batch before further diagnosis; otherwise usage continues rising. Then change its model runner away from a fresh full Claude Code process per item: batch many items per request, use the direct Anthropic API or a minimal runner without project/tool/skill context, use Haiku/Sonnet where quality permits, cap concurrency and total calls, and persist/reuse results. Context-file trimming helps interactive starts, but cannot compensate for thousands of fresh CLI invocations.
