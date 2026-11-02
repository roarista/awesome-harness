"""Regression checks for coach measurements and session-scoped hook advice."""
import datetime as dt
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
ADVISORY = ("Large shell output. Scope next output with rg or ranges; save full logs "
            "to a file and return exit status, relevant failures, and the artifact path.")


@pytest.fixture
def coach(tmp_path, monkeypatch):
    spec = importlib.util.spec_from_file_location("coach", ROOT / "tools/harness-coach.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    monkeypatch.setattr(Path, "home", lambda: tmp_path)
    module.PROJECTS = tmp_path / "projects"
    module.PROJECTS.mkdir()
    return module


def transcript(path, results):
    rows = []
    for call_id, text, is_error in results:
        rows.extend([
            {"message": {"content": [{"type": "tool_use", "id": call_id,
                                      "name": "Bash", "input": {}}]}},
            {"message": {"content": [{"type": "tool_result", "tool_use_id": call_id,
                                      "content": text, "is_error": is_error}]}},
        ])
    path.write_text("\n".join(json.dumps(row) for row in rows) + "\n")


def test_telemetry_uses_transcript_window(coach, tmp_path):
    transcript(coach.PROJECTS / "session.jsonl", [("ok", "done", False)])
    usage = tmp_path / ".claude/hooks/state/harness-usage.jsonl"
    usage.parent.mkdir(parents=True)
    now = dt.datetime.now()
    events = [
        {"ts": (now - dt.timedelta(days=8)).isoformat(), "event": "old", "session": "old"},
        {"ts": (now - dt.timedelta(hours=1)).isoformat(timespec="seconds"),
         "event": "graphify_run", "session": "current"},
        {"ts": "invalid", "event": "unparseable", "session": "bad"},
        {"event": "missing_timestamp", "session": "bad"},
    ]
    usage.write_text("\n".join(json.dumps(event) for event in events))
    digest = coach.build_digest(7, 30)
    assert "- graphify_run: 1" in digest
    assert "- sessions with any signal: 1" in digest
    assert "- old:" not in digest
    assert "- unparseable:" not in digest
    assert "- missing_timestamp:" not in digest
    assert "harness-usage telemetry (whole-window" in digest
    assert "tool-call mix (top-1 sample)" in digest


def test_keyword_mention_is_not_explicit_error(coach):
    path = coach.PROJECTS / "success.jsonl"
    transcript(path, [("success", "except Exception:\n    pass", False)])
    metrics = coach.mine_session(path)
    assert metrics["errors"] == 0
    assert metrics["keyword_mentions"] == 1
    digest = coach.build_digest(7, 30)
    assert "explicit tool errors: 0" in digest
    assert "keyword-only mentions: 1" in digest
    assert "serialized transcript bytes / 4; not billed tokens" in digest
    assert "results >2048 chars; usefulness unassessed" in digest
    assert "0 explicit tool errors, 1 keyword-only mentions" in digest


def test_repeated_error_examples_link_calls_and_are_bounded(coach):
    path = coach.PROJECTS / "errors.jsonl"
    transcript(path, [(f"call-{i}", line + "\n" + "x" * 250, True)
                      for i, line in enumerate(["Error: unavailable", " ERROR:  UNAVAILABLE ",
                                                "Error: unavailable", "Error: unavailable"])])
    metrics = coach.mine_session(path)
    assert metrics["errors"] == 4
    assert metrics["keyword_mentions"] == 0
    examples = next(iter(metrics["error_examples"].values()))
    assert len(metrics["error_signatures"]) == 1
    assert len(examples) == 3
    for i, example in enumerate(examples):
        assert example["transcript_path"] == str(path)
        assert example["tool_use_id"] == f"call-{i}"
        assert example["tool_name"] == "Bash"
        assert len(example["excerpt"]) <= 200
    digest = coach.build_digest(7, 30)
    assert "repeated explicit tool errors" in digest
    for i in range(3):
        assert f'"tool_use_id": "call-{i}"' in digest
    assert '"tool_use_id": "call-3"' not in digest
    assert str(path) in digest


def test_error_examples_are_capped_across_sessions(coach):
    for i in range(4):
        transcript(coach.PROJECTS / f"session-{i}.jsonl", [(f"id-{i}", "Error: same", True)])
    digest = coach.build_digest(7, 30)
    examples = [json.loads(line.removeprefix("  - ")) for line in digest.splitlines()
                if line.startswith("  - {")]
    assert "(4 explicit tool errors)" in digest
    assert len(examples) == 3
    assert len({example["tool_use_id"] for example in examples}) == 3


def run_hook(name, payload, home):
    env = dict(os.environ, HOME=str(home), HARNESS_HOOKS="on", PYTHONDONTWRITEBYTECODE="1")
    result = subprocess.run([sys.executable, str(ROOT / "hooks" / name)],
                            input=json.dumps(payload), text=True, capture_output=True,
                            env=env, timeout=10)
    assert result.returncode == 0, result.stderr
    assert result.stderr == ""
    return json.loads(result.stdout) if result.stdout else None


def test_skill_guard_compaction_rearms_only_its_session(tmp_path):
    load = {"hook_event_name": "PreToolUse", "tool_name": "Skill",
            "session_id": "test", "tool_input": {"skill": "awesomeharness"}}
    run = lambda payload: run_hook("skill-reinject-guard.py", payload, tmp_path)
    assert run(load) is None
    assert run(load)["hookSpecificOutput"]["permissionDecision"] == "deny"
    other = dict(load, session_id="other")
    assert run(other) is None
    assert run({"hook_event_name": "SessionStart", "session_id": "test",
                "source": "startup"}) is None
    assert run(load)["hookSpecificOutput"]["permissionDecision"] == "deny"
    assert run({"hook_event_name": "SessionStart", "session_id": "test",
                "source": "compact"}) is None
    assert run(load) is None
    assert run(other)["hookSpecificOutput"]["permissionDecision"] == "deny"


def test_bash_advisory_is_once_per_session(tmp_path):
    payload = {"hook_event_name": "PostToolUse", "tool_name": "Bash", "session_id": "bash"}
    run = lambda size: run_hook("token-discipline.py", dict(payload, tool_response="x" * size), tmp_path)
    assert run(100) is None
    assert run(20000) is None
    outputs = [run(25000), run(25000)]
    assert sum(output is not None for output in outputs) == 1
    assert outputs[0]["hookSpecificOutput"]["additionalContext"] == ADVISORY
    assert outputs[0]["hookSpecificOutput"]["hookEventName"] == "PostToolUse"


def test_read_warning_still_fires_on_third_full_read(tmp_path):
    payload = {"tool_name": "Read", "session_id": "read",
               "tool_input": {"file_path": "/example.py"}, "tool_response": "x" * 100}
    run = lambda data: run_hook("token-discipline.py", data, tmp_path)
    assert run(dict(payload, tool_input={"file_path": "/example.py", "limit": 10})) is None
    assert run(payload) is None
    assert run(payload) is None
    assert "fully re-read /example.py 3×" in run(payload)["hookSpecificOutput"]["additionalContext"]
    assert run(payload) is None


@pytest.mark.parametrize("name", ["skill-reinject-guard.py", "token-discipline.py"])
@pytest.mark.parametrize("payload", [[], None, "invalid"])
def test_hooks_fail_open(name, payload, tmp_path):
    assert run_hook(name, payload, tmp_path) is None


def test_settings_wiring():
    hooks = json.loads((ROOT / "templates/settings.json").read_text())["hooks"]
    compact = [h["command"] for group in hooks["SessionStart"] if group.get("matcher") == "compact"
               for h in group["hooks"]]
    assert any("skill-reinject-guard.py" in command for command in compact)
    bash = [h["command"] for group in hooks["PostToolUse"]
            if re.fullmatch(group.get("matcher", "(?!)"), "Bash") for h in group["hooks"]]
    assert any("token-discipline.py" in command for command in bash)
    assert not any("graphify-blindspot.py" in command for command in bash)
