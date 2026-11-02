# coach-fixes build report — 928f8209

Build and self-review complete. All requested verification commands pass. No commit or push.

## Scope and changed files

- `tools/harness-coach.py`: measurement labels, separate error counts, reporting-window telemetry, and bounded examples linked to tool calls.
- `hooks/skill-reinject-guard.py`: reset this session's awesomeharness sentinel on SessionStart(source=compact).
- `hooks/token-discipline.py`: once-per-session advisory for Bash responses longer than 20,000 characters.
- `templates/settings.json`: compact reset wiring and separate Bash token-discipline wiring.
- NEW `tests/test_coach_fixes.py`: 14 regression cases.
- This explicitly requested report: `.artifacts/agent-reports/coach-fixes-build.md`.

Read the propose-only audit first, concentrating on findings 1, 2, and 4. Did not edit the live ~/.claude tree, .northstar.md, .now.md, .planning/, or other implementation files. Pre-existing changes in .planning/COMPACT_HANDOFF.md, README.md, and tools/harness-coach.workstyle.md were left alone.

## Decisions and reuse

REUSE: `hooks/_hookout.py:45` once(), `:84` sid_of(), inject(), and its STATE_DIR plus SHA-1 sentinel naming. The reset reproduces that existing path format directly; no helper or dependency was added.

ADAPT: coach's existing days/cutoff and mine_session/build_digest flow. The tool-use ID map associates error results with tool names. Signatures combine tool name with the first nonempty error line, with whitespace collapsed and case folded. Both per-session and digest aggregation retain at most three examples per signature; the digest renders signatures repeated at least twice across its deep sample.

BUILD: one supplied unit with the exact five implementation/test paths. Existing lower-level helpers cover the required hook state and output behavior.

To keep coach within its explicit 413-line allowance, removed the unused text_bytes metric and trivial token_proxy wrapper, inlined integer division, and shortened introductory documentation and redundant comments. A repository Python search found no other consumers of the removed wrapper or metric.

## Behavior and self-review

- Serialized transcript storage is labeled “serialized transcript bytes / 4; not billed tokens.” Large results are labeled “results >2048 chars; usefulness unassessed.”
- Only tool_result is_error=true increments explicit tool errors. Successful keyword matches increment keyword-only mentions. Both counts appear in session rows.
- Telemetry events use the same lower cutoff as transcript selection. Missing or unparseable timestamps are excluded. The header says whole-window; tool mix identifies the top-N session sample.
- Repeated explicit-error examples carry transcript_path, tool_use_id, tool_name, and an excerpt of at most 200 characters.
- SessionStart(compact) removes only the matching session's awesomeharness sentinel. Startup and other sessions preserve their sentinels. The PreToolUse path, two-hour TTL, and deny response remain unchanged.
- Bash output at 20,000 characters remains silent; larger output injects the exact requested advisory once per session. Existing full-Read counting and its third-read warning are unchanged.
- Bash has its own PostToolUse entry; graphify-blindspot remains attached to Read rather than Bash.
- Both hooks preserve their fail-open outer handlers and exit zero for malformed payloads.

Self-review checked the diff against the unit, timestamp parsing, cross-session example capping, session isolation, Bash threshold and once behavior, Read navigation exemption, malformed payloads, and settings matcher scope. No independent auditor was launched as part of this builder unit.

## Before/after line counts

| File | Before | After |
| --- | ---: | ---: |
| tools/harness-coach.py | 413 | 408 |
| hooks/skill-reinject-guard.py | 59 | 69 |
| hooks/token-discipline.py | 90 | 96 |
| templates/settings.json | 189 | 199 |
| tests/test_coach_fixes.py | new | 176 |

Actual final counts:

```text
     408 tools/harness-coach.py
      69 hooks/skill-reinject-guard.py
      96 hooks/token-discipline.py
     199 templates/settings.json
     176 tests/test_coach_fixes.py
     948 total
```

## Verification — real output

The default /usr/bin/python3 initially reported “No module named pytest.” No packages were installed. Verification used the existing Python/pytest environment at /Users/rodrigoarista/Downloads/virality-trends/.venv/bin via PATH. PYTHONDONTWRITEBYTECODE=1 and PYTEST_ADDOPTS='-p no:cacheprovider' avoided repository cache writes; PYTEST_DISABLE_PLUGIN_AUTOLOAD=1 excluded unrelated environment plugins. Hook subprocesses use temporary HOME directories.

### Requested pytest command

`python3 -m pytest tests/test_coach_fixes.py -q`

Environment: PATH=/Users/rodrigoarista/Downloads/virality-trends/.venv/bin:$PATH, PYTHONDONTWRITEBYTECODE=1, PYTEST_DISABLE_PLUGIN_AUTOLOAD=1, PYTEST_ADDOPTS='-p no:cacheprovider'.

Exit status: 0

```text
..............                                                           [100%]
14 passed in 0.70s
```

### Requested JSON command

`python3 -c "import json;json.load(open('templates/settings.json'))"`

Exit status: 0. Actual stdout/stderr are empty:

```text
```

### Requested line-count command

`wc -l tools/harness-coach.py`

Exit status: 0

```text
     408 tools/harness-coach.py
```

### Additional checks

`git diff --check` exited 0, with empty output.

The same new tests were run against temporary copies of the original HEAD implementation/configuration (the working files were not reverted). Actual result:

```text
7 failed, 7 passed in 0.60s
baseline exit status: 1
```

The seven expected failing cases were telemetry-window filtering, keyword-only classification, call-linked examples, cross-session example capping, compaction reset, Bash advisory, and settings wiring. The unchanged Read and malformed-payload cases passed.

Repo-wide check-all was not run: it can write global hook state and perform broader checks outside this unit. No repo-wide readiness or independent-audit claim is made.

## git diff --stat — real output

This requested unfiltered stat includes the three pre-existing modified files noted above. Git does not include untracked tests or reports in ordinary diff --stat.

```text
 .planning/COMPACT_HANDOFF.md     | 172 ++++++++++++++-------------------------
 README.md                        |   2 +-
 hooks/skill-reinject-guard.py    |  10 +++
 hooks/token-discipline.py        |   6 ++
 templates/settings.json          |  10 +++
 tools/harness-coach.py           |  97 +++++++++++-----------
 tools/harness-coach.workstyle.md |  30 ++-----
 7 files changed, 139 insertions(+), 188 deletions(-)
```

Scoped tracked-file stat:

```text
 hooks/skill-reinject-guard.py | 10 +++++
 hooks/token-discipline.py     |  6 +++
 templates/settings.json       | 10 +++++
 tools/harness-coach.py        | 97 ++++++++++++++++++++-----------------------
 4 files changed, 72 insertions(+), 51 deletions(-)
```

New test stat (`git diff --no-index --stat -- /dev/null tests/test_coach_fixes.py`; exit 1 means a difference):

```text
 /dev/null => tests/test_coach_fixes.py | 176 +++++++++++++++++++++++++++++++++
 1 file changed, 176 insertions(+)
```

## Pending and limits

No requested implementation or focused verification remains pending. Changes are local and uncommitted; live settings were not changed. Transcript sampling and the existing 45,000-character digest cap remain in effect. Telemetry uses the emitter's existing local ISO timestamps and the existing transcript selection cutoff.
