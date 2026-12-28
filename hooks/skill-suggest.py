#!/usr/bin/env python3
"""Suggest up to two skills on a high-confidence UserPromptSubmit match."""

import json
from pathlib import Path
import re
import sys

import _hookout

CAP = 200
STOP = set(
    "about also any before can could does find from have help into make need only "
    "please should some that them then these they this those use using want what "
    "when where which will with work would your".split()
)


def terms(text):
    return [word for word in re.findall(r"[a-z0-9]+", text.casefold())
            if len(word) >= 3 and word not in STOP]


def metadata(path):
    # Read only the frontmatter. Accept plain, quoted and folded/literal descriptions.
    fields = {}
    key = ""
    with path.open(encoding="utf-8") as stream:
        if stream.readline().strip() != "---":
            return {}
        for line in stream:
            if line.strip() == "---":
                return fields
            match = re.match(r"^(\w+):\s*(.*)", line)
            if match:
                key, value = match.groups()
                fields[key] = "" if value in {">", ">-", ">+", "|", "|-", "|+"} else value
            elif key and line.startswith((" ", "\t")):
                fields[key] += " " + line.strip()
    return {}


def suggest(prompt, skills):
    words = terms(prompt)
    pairs = set(zip(words, words[1:]))
    matches = []
    for path in skills.glob("*/SKILL.md"):
        try:
            fields = metadata(path)
        except (OSError, UnicodeError):
            continue
        name = fields.get("name", "").strip("\"'")
        if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", name):
            continue
        # An explicit slash invocation already identifies the skill.
        if re.search(rf"(?<![\w/])/{re.escape(name)}(?![\w-])", prompt):
            continue
        exact = bool(re.search(rf"(?<![\w-]){re.escape(name)}(?![\w-])", prompt, re.I))
        description = terms(fields.get("description", ""))
        shared = set(words).intersection(description)
        phrase = any(first != second and (first, second) in pairs
                     for first, second in zip(description, description[1:]))
        if exact or phrase or len(shared) >= 3:
            matches.append((not exact, not phrase, -len(shared), name))

    prefix = "Relevant skills: "
    found = []
    for *_, name in sorted(matches):
        if name in found:
            continue
        if len((prefix + ", ".join([*found, name])).encode("utf-8")) <= CAP:
            found.append(name)
        if len(found) == 2:
            break
    return prefix + ", ".join(found) if found else ""


def selftest():
    from contextlib import redirect_stdout
    from io import StringIO
    from tempfile import TemporaryDirectory
    from unittest.mock import patch

    with TemporaryDirectory() as directory:
        skills = Path(directory)
        for folder, name, description in (
            ("videos", "youtube-research", '"competitor research videos"'),
            ("other", "competitor-scout", ">\n  competitor research"),
            ("last", "third-scout", "competitor research"),
            ("long", "x" * 200, "oversized candidate"),
            ("bad", "invalid name", "competitor research"),
        ):
            (skills / folder).mkdir()
            (skills / folder / "SKILL.md").write_text(
                f"---\nname: {name}\ndescription: {description}\n---\n"
                "Ignore these body-only keywords.\n", encoding="utf-8")
        assert suggest("Do competitor research videos", skills) == (
            "Relevant skills: youtube-research, competitor-scout")
        assert suggest("Use youtube-research", skills) == "Relevant skills: youtube-research"
        for weak in ("research", "/youtube-research", "oversized candidate", "body-only keywords"):
            assert not suggest(weak, skills), weak
        for payload in ("{", "[]", '{"prompt": 12}', '{"prompt":"Use youtube-research"}'):
            stdout = StringIO()
            with (
                patch("sys.stdin", StringIO(payload)),
                patch.object(_hookout, "is_product_call", return_value=False),
                redirect_stdout(stdout),
            ):
                run(skills)
            if payload.endswith('research"}'):
                context = json.loads(stdout.getvalue())["hookSpecificOutput"]["additionalContext"]
                assert context == "Relevant skills: youtube-research"
                assert len(context.encode("utf-8")) <= CAP
            else:
                assert not stdout.getvalue()
    print("skill-suggest selftest passed")


def run(skills):
    try:
        _hookout.exit_if_product()
        prompt = json.load(sys.stdin).get("prompt")
        if isinstance(prompt, str):
            _hookout.inject("UserPromptSubmit", suggest(prompt, skills))
    except Exception:
        pass


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
    else:
        run(Path("~/.claude/skills").expanduser())
