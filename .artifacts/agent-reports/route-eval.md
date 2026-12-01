# route-eval builder report (2026-10-03, revised after the coordinator's codex-alias evidence)

Repo ~/Downloads/free-model-router, branch `route-eval` (from main, not pushed).
Commits: 96e20ec (U1 skills), 5906abc (U2 eval code), d23e4f9 (first results doc), and the
codex-alias revision commit (see git log).

## Verdict (rule and metrics unchanged)
| legacy `codex` mapping | rules | Laya head |
|---|---|---|
| per-month dominant (2026-09 -> gpt-6-sol, strong), PRIMARY | BEATS, M2 63.3% (38/60) vs 1.7% (1/60) | BEATS, M2 60.0% (36/60) vs 1.7% |
| gpt-6-astra (sensitivity) | DOES NOT BEAT, M2 38/60 vs 38/60 | DOES NOT BEAT, M2 36/60 vs 38/60 |

- The verdict depends entirely on the codex mapping.
- The router "wins" M2 by picking opus-5-5 for 261/261 rows. It also upgrades 90/139 passes, and its
  thrift is 0/100 vs legacy 40/100 (M3, which the rule does not weigh).
- M1 CIs overlap: 69.0% [57.5, 78.6] vs 70.6% [62.2, 77.9].
- M4 design flaw (reported, not fixed): 75/77 risk rows are audit tasks, which never get a
  meta-auditor, so M4 router >= legacy (2/77 vs 0/77) was satisfied trivially.

## Codex alias evidence
Coordinator's ~/.codex/sessions rollout counts, cited in route_eval.py:
- 2026-08: gpt-5.6-sol 1788 (carded, strong).
- 2026-09: gpt-6-sol 1170.
- Oct+: config.toml default gpt-6.1-sol, which has no card -> gpt-6-sol.
- All held-out rows are 2026-09.
- `fmr route-eval --codex gpt-6-astra` reproduces the sensitivity row.

## U1
- `roles.current_skills` maps orient -> code-decompose and drops check-all, goal, recall and state-trim.
- `roles.with_gate`: for audits, the VERIFY line names tools/check-all/check_all.sh.
- Applied in features (the rules `_skills` path and the FMR_LAYA=1 best_skill path; the head path
  reuses `_skills`) and in policy.
- label_run: `SKILLS={"code-decompose"}` and the teacher prompt updated to match.
- Deviation: fmr/policy.py is not in the FILE PLAN and got a +1 line edit (136->137) to apply
  current_skills and the gate. This was the only place to name the gate on the VERIFY line.
- Not changed (outside the plan): spike/laya_features.py still offers the retired names to
  zero-shot Laya. Its output is mapped, so nothing retired reaches the router output.
  data/labels.jsonl still holds old skill names; it is only training data.

## Held-out split
Pass/reject taskset rows whose task_key is not a train-split key under laya_train.split():
261 rows, of which 64 are teacher-labeled test rows. The date fallback was not needed.

## Tests
155 pass (139 + 3 U1 + 13 route-eval). Mutation checks:
- M2 `>` -> `>=` fails test_m2_tie_does_not_beat.
- M4 `>=` -> `>` fails 5 VerdictTest cases.
Both reverted.

## Budgets
roles 95/95, features 192/196, label_run 178 (unchanged), route_eval 160/170, metrics 80/140,
cli 112/115, test 137/150.

## Limits
Historical outcomes cannot score counterfactual picks. Tier is a coarse proxy. Legacy --files is
unknown (0). 56/77 risk labels come from rules. 13 (rules) / 19 (head) tier-disagreement rows need
a prospective A/B test.
