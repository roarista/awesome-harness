# How the operator works (read before calling anything "waste")

- Fixes must activate conversationally through existing hooks or context; never rely on manual skill/slash-command invocation.
- Reading/summarizing subagents are intentional; flag only evidenced duplication.
- Session-start STATE/handoff/.now reads are intentional re-grounding.
- Judge long runs by verified repeated failures and outcomes, not call count.
- Hardware constraints: unknown.
