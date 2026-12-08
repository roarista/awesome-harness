# Perf check: vet a number before you report or act on it

Adapted from pstack `benchmark-checklist` + `principle-explain-the-number` (MIT, Lauren Tan, github.com/backnotprop/pstack). Load only when a unit makes a speed, size, cost or throughput claim.

Before running: write the claim you expect to ship ("export p50 30% faster on the 60k-row set"), read what the script times and ignores, check `uptime`; if the box is busy, interleave sides.

1. **Limiter (why not 2x?)** Name what bounds the number from a profile/counters taken in a separate, unreported run (`py-spy`, `node --cpu-prof`, `top`, I/O wait). A guess from reading code is not a limiter. Check the load generator is not the bottleneck.
2. **Tuned alike?** Both sides run as prod runs: release build, prod flags, same data, same cache warmth, batching/pools. A side on defaults means you compared configs, not code.
3. **Inside physical limits?** Bytes/s vs disk/network, ops/s x cost vs cores. Removing a piece that takes 10% of the run caps the win at ~11%. Past a limit = you measured a cache, a no-op or a bug.
4. **Errors counted?** Count failures and check outputs are correct, not just present. Fast rejections fake speed.
5. **Reproduces?** >=5 runs per side, alternating A/B. Report median and range. Gap smaller than spread = no measurable difference.
6. **Matters end to end?** Report a micro win as a share of the user-facing path.
7. **Work happened?** Confirm the timed region did the work (rows written, request served, result used; no un-awaited promises or un-iterated generators).

Report: verdict first (faster / slower / no difference / inconclusive), one number with unit, run count, range, limiter. Missing limiter, untuned side, or unchecked 4/7 = inconclusive. A one-run ballpark is fine when asked for, but still check 4 and 7 and say it is one run.

Audit: a perf claim in a unit report or commit without run count, range and limiter is MEDIUM.
