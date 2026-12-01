# U11 router-dispatch (branch: unit/U11-router-dispatch)
CONTEXT: Prose rule "builders run in the cloud" (~/.claude/CLAUDE.md:11) is loaded but ignored: 2026-12-01 virality-pipeline sessions launched 11 local builders, 0 dispatch-cloud.sh calls. Router output is followed far more (mulch gates-in-tools). tools/route-model.sh:44-51 prints AGENT/MODEL/EFFORT for fmr builds; legacy table from :67 sets is_judgment (audit/review/analysis words, :74). No new hooks (Ro 2026-12-01: keep it simple).
REUSE: is_judgment regex at tools/route-model.sh:74; tests/test_route_only_gate.py style.
CHANGE: tools/route-model.sh only + new tests/test_route_dispatch.sh. For a LAUNCH that is a build (not is_judgment; compute it before the fmr branch so both paths use it), append one line: `DISPATCH: cloud -> ~/.claude/tools/dispatch-cloud.sh <spec>   (local builder only with LOCAL-BUILD: <reason>)` when the caller repo ($FMR_CWD) has an origin URL containing github.com; otherwise `DISPATCH: local (no GitHub origin)`. Judgment/audit tasks print nothing new. Test with FMR_DISABLE=1 (legacy path) in temp repos: github origin + build task -> DISPATCH: cloud; no origin -> DISPATCH: local; audit task -> no DISPATCH line. Net growth <=15 lines.
OUT-OF-SCOPE: free-model-router repo, hooks, agent-gate, settings.
GOAL: every build routing answer tells the agent to dispatch to the cloud.
VERIFY:
```bash
bash -n tools/route-model.sh
bash tests/test_route_dispatch.sh
python3 tests/test_route_only_gate.py
```
