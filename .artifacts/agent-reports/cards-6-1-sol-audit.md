# Audit: gpt-6.1-sol card + route-eval card snapshot (branch `balance`)

VERDICT: PASS

## Scope
git diff on data/models.json, fmr/route_eval.py, tests/test_route_eval.py,
tests/test_route_real.py + new untracked data/route-eval-models.json.

## (a) New card validation
- card_check.validate(gpt-6.1-sol) returns [] (no errors) with null benchmarks — null-valued
  benchmark entries that carry source+read+note pass. `cards --stale` reports none stale.
- quota_weight 20.0 is internally consistent with the notes: 50/2.5 input and 250/12.5 output =
  20x GPT-6 Luna; cached 2.5/0.25 = 10x. The 20.0 figure is the input/output ratio, as stated.
- Sources are well-formed real-looking URLs (developers.openai.com, xenospectrum, endorlabs,
  unite.ai, emergent.sh) and pass url_ok. Card honestly discloses that the two official
  openai.com pages returned HTTP 403 and that vendor numbers come from secondary reports. Could
  not web-verify each URL live (read-only, no paid calls), but disclosure is sound.

## (b) data/route-eval-models.json
- Byte-identical to `git show HEAD:data/models.json` (diff empty). Faithful snapshot of all 17
  pre-change cards including the 7 removed OpenAI cards.
- `fmr route-eval` reproduces docs/route-eval-2026-10-03.md exactly: M1 69.0% (49/71), M2 63.3%,
  picks gpt-6-sol 248 / claude-opus-5-5 250 / gpt-6-astra 11. Historical replay intact.

## (c) Live routes
- "implement a new CLI flag..." -> builder gpt-6.1-sol (codex), auditor claude-opus-5-5 (opus)
- "debug a failing pytest..."   -> builder gpt-6.1-sol (codex), auditor claude-opus-5-5 (opus)
- "audit this diff..."          -> builder claude-opus-5-5 (opus), auditor none
- "research which python CLI..." -> builder claude-sonnet-5 (claude), auditor gpt-6.1-sol
  (codex-audit, cross-family)
Every Codex pick is gpt-6.1-sol. No removed card is ever selected. Audits of Claude builds go to
gpt-6.1-sol via codex-audit (confirmed in the research case).

## (d) Hardcoded removed ids
- Only occurrence of a removed id outside the eval snapshot: fmr/add_model.py:30, a docstring
  placeholder ("e.g. gpt-6-astra"). Cosmetic, no behavior. (LOW)
- route_eval.py references removed ids via CODEX_BY_MONTH/NO_CARD, but those resolve against the
  eval-local snapshot (which contains them); test_replay_defaults_keep_historical_cards guards it.
- policy.py / cli_route.py: no hardcoded removed ids. wait.offer/roles not degraded.

## (e) Tests
`.venv/bin/python -m unittest discover -q` -> Ran 162 tests, OK.

## Findings
- LOW: add_model.py:30 docstring example still names removed `gpt-6-astra`. Fix: change example
  to `gpt-6.1-sol`.

No orientation files touched by the diff.
