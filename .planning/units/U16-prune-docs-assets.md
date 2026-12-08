# U16 prune-docs-assets (branch: unit/U16-prune-docs-assets)
CONTEXT: .artifacts/agent-reports/cleanup-verify-callers.md SAFE rows 25,26,28,29,31,35,41,42,45 (Ro approved 2026-12-08). UNSAFE rows untouched (STATE-ARCHIVE-2026-10-21.md, harness-slim.md, .findings, .codemap, .repowise, taskset.jsonl).
REUSE: git rm / git mv; .gitignore.
CHANGE: git rm scripts/gen_benchmark_svg.py, assets/benchmark.svg, assets/hero.svg, assets/benchmark-hero.jpeg, .artifacts/cross-audit/, docs/HOW_TO_CALL_BUILDERS.md; git mv .planning/{ASK-LEDGER,CONTEXT-BUDGET-PLAN,HARNESS_DIRECTION,LIGHTWEIGHT-HARNESS-PLAN}.md into .planning/archive/; in .artifacts/agent-reports/ remove tracked reports older than 2026-11-15 EXCEPT harness-slim.md, cleanup-verify-*.md, cloud-*.md, u1*/u13* audits; rm -rf .vscode/ if tracked; add `.artifacts/cloud-dispatch.log`, `.pytest_cache/`, `__pycache__/` to .gitignore if absent. STOP and report if rg finds a live (non-archive) reference to a removed path.
FIX ROUND 1 (audit u14-u19-audit.md U16, LOW): docs/audits/2026-10-01/opus48-cross-audit.md:5 and docs/audits/2026-10-02/awesomeharness-skill-effect.md:210 point at deleted evidence; replace with "removed in U16 (see git history <sha>)". Continue on the existing branch.
OUT-OF-SCOPE: hooks/, tools/, UNSAFE rows, README.md hero-banner-v3.png.
GOAL: SAFE doc/asset/report paths gone or archived; README and gates intact.
VERIFY:
```bash
for p in scripts/gen_benchmark_svg.py assets/benchmark.svg assets/hero.svg docs/HOW_TO_CALL_BUILDERS.md .artifacts/cross-audit .planning/HARNESS_DIRECTION.md; do test ! -e $p || exit 1; done
test -f .artifacts/agent-reports/harness-slim.md && test -f .planning/STATE-ARCHIVE-2026-10-21.md && test -f assets/hero-banner-v3.png
grep -q 'cloud-dispatch.log' .gitignore
bash tools/git-hooks/test_gates2.sh >/dev/null && python3 hooks/agent-gate.py --selftest >/dev/null
```
