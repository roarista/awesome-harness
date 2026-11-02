#!/usr/bin/env python3
"""harness-coach — propose-only weekly report from deterministic session metrics.
Writes ~/Downloads/harness-coach/YYYY-MM-DD.md atomically; never edits the harness.
Run: python3 harness-coach.py [--days 7] [--deep 30] [--no-model]
"""
import argparse
import datetime as dt
import json
import os
import re
import subprocess
import sys
import tempfile
from collections import Counter, defaultdict
from pathlib import Path

PROJECTS = Path.home() / ".claude" / "projects"
OUTDIR = Path.home() / "Downloads" / "harness-coach"
OVERSIZE = 2048          # result length threshold; usefulness unassessed
REREAD_N = 3             # same file Read >= this many times in a session = churn
DIGEST_CAP = 45000       # hard cap on chars handed to the model
MODEL_TIMEOUT = 900      # codex exec can be slow; weekly batch, generous
PRIOR_N = 4
PRIOR_CAP = 4000


def _prior_reports() -> list[Path]:
    """Date-named weekly reports only, newest first."""
    today = dt.date.today().isoformat()
    try:
        return sorted(
            (p for p in OUTDIR.glob("[0-9]*-[0-9]*-[0-9]*.md") if p.stem != today),
            key=lambda p: p.name, reverse=True,
        )[:PRIOR_N]
    except OSError:
        return []


def prior_findings() -> str:
    """Return unique finding headings from recent reports, newest first."""
    try:
        reports = _prior_reports()
        seen, lines = set(), []
        for report in reports:
            for line in report.read_text(errors="replace").splitlines():
                if not (line.startswith("#") or re.match(r"^\s*\*\*\d+\.", line)):
                    continue
                title = line.strip()
                if title in seen:
                    continue
                seen.add(title)
                dated = f"{report.stem}: {title}"
                if len("\n".join(lines + [dated])) > PRIOR_CAP:
                    return "\n".join(lines)
                lines.append(dated)
        return "\n".join(lines)
    except OSError:
        return ""


def mine_session(path: Path) -> dict:
    """Deep per-session metrics and bounded, call-linked error evidence."""
    tools = Counter()
    reads = Counter()          # file_path -> times Read
    toolres_bytes = 0
    oversize_hits = 0
    errors = keyword_mentions = 0
    calls, error_signatures, error_examples = {}, Counter(), defaultdict(list)
    for ln in path.read_text(errors="replace").splitlines():
        try:
            obj = json.loads(ln)
        except Exception:
            continue
        msg = obj.get("message") or obj
        content = msg.get("content")
        if not isinstance(content, list):
            continue
        for it in content:
            if not isinstance(it, dict):
                continue
            t = it.get("type")
            if t == "tool_use":
                name = it.get("name", "?")
                calls[it.get("id")] = name
                tools[name] += 1
                if name == "Read":
                    fp = (it.get("input") or {}).get("file_path", "")
                    if fp:
                        reads[fp] += 1
            elif t == "tool_result":
                c = it.get("content", "")
                if isinstance(c, list):
                    c = " ".join(x.get("text", "") for x in c if isinstance(x, dict))
                c = str(c)
                toolres_bytes += len(c)
                if len(c) > OVERSIZE:
                    oversize_hits += 1
                if it.get("is_error") is True:
                    errors += 1
                    tool_id = it.get("tool_use_id")
                    name = calls.get(tool_id, "?")
                    first = next((line.strip() for line in c.splitlines() if line.strip()), "")
                    signature = (name, " ".join(first.split()).casefold())
                    error_signatures[signature] += 1
                    if len(error_examples[signature]) < 3:
                        error_examples[signature].append({"transcript_path": str(path),
                            "tool_use_id": tool_id, "tool_name": name, "excerpt": c[:200]})
                elif re.search(r"\b(error|failed|command not found|traceback|exception)\b", c, re.I):
                    keyword_mentions += 1
    rereads = {fp: n for fp, n in reads.items() if n >= REREAD_N}
    return {
        "tools": tools,
        "tool_calls": sum(tools.values()),
        "rereads": rereads,
        "toolres_bytes": toolres_bytes,
        "oversize_hits": oversize_hits,
        "errors": errors,
        "keyword_mentions": keyword_mentions,
        "error_signatures": error_signatures, "error_examples": error_examples,
    }


def build_digest(days: int, deep: int) -> str:
    cutoff = dt.datetime.now().timestamp() - days * 86400
    files = [p for p in PROJECTS.rglob("*.jsonl") if p.stat().st_mtime >= cutoff]
    if not files:
        return ""

    per_project = defaultdict(lambda: {"sessions": 0, "bytes": 0})
    sized = []
    for p in files:
        proj = p.parent.name
        b = p.stat().st_size
        per_project[proj]["sessions"] += 1
        per_project[proj]["bytes"] += b
        sized.append((b, p))
    total_bytes = sum(b for b, _ in sized)
    sized.sort(reverse=True)

    agg_tools = Counter()
    agg_oversize = agg_errors = agg_keywords = agg_toolres = 0
    error_signatures, error_examples = Counter(), defaultdict(list)
    reread_rows, offender_rows = [], []
    for b, p in sized[:deep]:
        m = mine_session(p)
        agg_tools.update(m["tools"])
        agg_oversize += m["oversize_hits"]
        agg_errors += m["errors"]
        agg_keywords += m["keyword_mentions"]
        error_signatures.update(m["error_signatures"])
        for signature, examples in m["error_examples"].items():
            error_examples[signature].extend(examples[:3 - len(error_examples[signature])])
        agg_toolres += m["toolres_bytes"]
        if m["rereads"]:
            worst = sorted(m["rereads"].items(), key=lambda kv: -kv[1])[:3]
            reread_rows.append((p.parent.name, sum(m["rereads"].values()), worst))
        offender_rows.append((p.parent.name, b // 4, m["tool_calls"],
                              m["oversize_hits"], m["errors"], m["keyword_mentions"]))
    reread_rows.sort(key=lambda r: -r[1])
    offender_rows.sort(key=lambda r: -r[1])

    L = []
    L.append(f"# session digest — last {days} days")
    L.append(f"- total sessions: {len(files)}")
    L.append(f"- total volume: {total_bytes/1e6:.0f} MB ({total_bytes // 4:,} serialized transcript bytes / 4; not billed tokens)")
    L.append(f"- deep-parsed: top {min(deep,len(files))} biggest sessions\n")

    L.append("## volume by project")
    for proj, d in sorted(per_project.items(), key=lambda kv: -kv[1]["bytes"])[:15]:
        L.append(f"- {proj}: {d['sessions']} sessions, {d['bytes']/1e6:.0f} MB")

    L.append(f"\n## tool-call mix (top-{min(deep, len(files))} sample)")
    for name, n in agg_tools.most_common(15):
        L.append(f"- {name}: {n}")
    L.append(f"\n- results >{OVERSIZE} chars; usefulness unassessed: {agg_oversize}")
    L.append(f"- tool_result bytes (deep sample): {agg_toolres/1e6:.1f} MB")
    L.append(f"- explicit tool errors: {agg_errors}")
    L.append(f"- keyword-only mentions: {agg_keywords}")
    L.append("\n## repeated explicit tool errors (top-N sample; up to 3 examples each)")
    for signature, n in error_signatures.most_common():
        if n >= 2:
            L.append(f"- {signature[0]}: {signature[1]} ({n} explicit tool errors)")
            L.extend("  - " + json.dumps(example) for example in error_examples[signature])

    L.append("\n## worst file re-read churn (same file Read many times in one session)")
    for proj, tot, worst in reread_rows[:12]:
        w = ", ".join(f"{Path(fp).name}×{n}" for fp, n in worst)
        L.append(f"- {proj}: {tot} redundant reads — {w}")

    L.append("\n## biggest sessions (serialized transcript bytes / 4; not billed tokens)")
    for proj, size, calls, over, err, keywords in offender_rows[:12]:
        L.append(f"- {proj}: {size:,} bytes / 4, {calls} calls, {over} results >2048 chars; usefulness unassessed, {err} explicit tool errors, {keywords} keyword-only mentions")

    try:
        usage = Path.home() / ".claude" / "hooks" / "state" / "harness-usage.jsonl"
        if usage.exists():
            ev = Counter()
            sess = set()
            for ln in usage.read_text(errors="replace").splitlines():
                try:
                    o = json.loads(ln)
                    if dt.datetime.fromisoformat(o["ts"]).timestamp() < cutoff:
                        continue
                except Exception:
                    continue
                ev[o.get("event", "?")] += 1
                sess.add(o.get("session", "?"))
            if ev:
                L.append("\n## harness-usage telemetry (whole-window; all events within reporting window)")
                L.append(f"- sessions with any signal: {len(sess)}")
                for name, n in ev.most_common():
                    L.append(f"- {name}: {n}")
    except Exception as e:
        L.append(f"\n## harness-usage telemetry (whole-window)\n(UNAVAILABLE: {type(e).__name__}: {e})")

    return "\n".join(L)[:DIGEST_CAP]


HOOKS_DIR = Path.home() / ".claude" / "hooks"
SKILLS_DIR = Path.home() / ".claude" / "skills"
TOOLS_DIR = Path.home() / ".claude" / "tools"
CLAUDEMD = Path.home() / ".claude" / "CLAUDE.md"
SETTINGS = Path.home() / ".claude" / "settings.json"
WORKSTYLE = Path(__file__).with_name("harness-coach.workstyle.md")
SNAP_CAP = 12000


def _first_doc(path: Path) -> str:
    """One-line purpose of a hook/tool: first docstring or comment after shebang."""
    try:
        for ln in path.read_text(errors="replace").splitlines()[:12]:
            s = ln.strip().strip('"').strip("#").strip()
            if s and not s.startswith(("#!", '"""', "'''", "import", "from", "<?", "//")):
                return s[:100]
    except Exception:
        pass
    return ""


def harness_snapshot() -> str:
    """What the harness ALREADY has — so the model grounds advice instead of
    reinventing what exists. CLAUDE.md + wired hooks + skills + tools."""
    L = ["# CURRENT HARNESS (already installed — do NOT propose what exists here)"]
    if CLAUDEMD.exists():
        L.append("\n## global CLAUDE.md\n" + CLAUDEMD.read_text(errors="replace")[:3500])
    L.append("\n## hooks/ (installed)")
    for p in sorted(HOOKS_DIR.glob("*")):
        if p.suffix in (".py", ".sh", ".js"):
            L.append(f"- {p.name}: {_first_doc(p)}")
    L.append("\n## skills/ (installed)")
    L.append(", ".join(sorted(d.name for d in SKILLS_DIR.iterdir() if d.is_dir())) if SKILLS_DIR.exists() else "(none)")
    L.append("\n## tools/ (installed)")
    L.append(", ".join(sorted(p.name for p in TOOLS_DIR.iterdir())) if TOOLS_DIR.exists() else "(none)")
    if SETTINGS.exists():
        try:
            hk = json.loads(SETTINGS.read_text()).get("hooks", {})
            wired = {ev: [h.get("command", "").split("/")[-1].strip('"')
                          for grp in arr for h in grp.get("hooks", [])]
                     for ev, arr in hk.items()}
            L.append("\n## settings.json hook wiring\n" + json.dumps(wired, indent=0)[:1500])
        except Exception as e:
            L.append(f"\n## settings.json hook wiring\n(UNAVAILABLE: {type(e).__name__}: {e})")
    return "\n".join(L)[:SNAP_CAP]


RUBRIC = """You are a senior harness engineer auditing an agentic Claude Code setup.
You are given the CURRENT HARNESS (what is already installed) and a DIGEST of real
sessions. CRITICAL: ground every finding in the current harness. For each finding,
tag it [NEW], [IMPROVE <existing file/skill>], or [ALREADY-COVERED-BY <x>] and do
NOT propose a hook/skill/rule that already exists — if it exists but isn't working,
say why and how to fix the existing one. Reference real filenames from the snapshot.
Known levers (ground your advice in these, add others you know):
TOKENS: targeted Reads with offset/limit over full re-reads; never re-read a file
you just edited; grep/rg over cat; truncate or avoid dumping huge tool_results;
parallelize independent tool calls; cache stable context; avoid redundant subagent
spawns; one-feature loops over hundreds of micro-prompts.
CODE QUALITY: decompose to spec'd units (CONTEXT/CHANGE/GOAL/VERIFY) for cheap
workers + an independent auditor; leave one runnable check per non-trivial unit;
prefer stdlib/native over new deps; shortest working diff.
Before calling a pattern "waste", CHECK IT AGAINST THE OPERATOR WORKSTYLE block.
Some high-volume patterns are deliberate technique: subagents that read/summarize
to keep the orchestrator lean are NOT waste (only flag redundant fanout — same
file re-fetched, unused outputs, a subagent for a trivial grep); session-start
re-reads of STATE.md/.handoff/.now are intended re-grounding; judge megasessions
by error rate + repeated identical failures, not raw call count. And never
propose a manually-invoked skill — he works conversationally, so fixes must be
ambient (hook / CLAUDE.md / injected context).
BIAS TO CUT, NOT ADD (empirical — arxiv 2602.11988: LLM-generated context files
REDUCED task success ~2% at +23% cost; more static context usually hurts). So:
prefer DELETING or SHRINKING a rule/doc/injection over adding one; every proposal
that ADDS tokens to the standing context must justify why the win beats the
per-turn cost it imposes; and actively hunt for stale/duplicated/never-obeyed
context already installed that should be removed. A shorter harness that is
actually obeyed beats a bigger one that is skimmed.
The prior-report section lists finding titles already proposed. Do NOT re-propose
one as new; if it remains worthwhile, label it `[REPEAT n]` and add a one-line
`STATUS` verified against the live tree. Prefer genuinely NEW findings.
Your job: from the DIGEST of real sessions below, produce a PROPOSE-ONLY report.
Rank findings by token/quality impact. For each: the evidence in the digest, the
concrete fix, and a suggested diff to CLAUDE.md / a hook / a skill. Be specific and
lazy — no fluff. End with the single highest-leverage change to make this week."""


def _workstyle() -> str:
    try:
        return WORKSTYLE.read_text(errors="replace").strip()
    except Exception:
        return ""


def call_gpt55(digest: str, snapshot: str) -> str:
    ws = _workstyle()
    ws_block = f"\n\n=== OPERATOR WORKSTYLE (weigh before judging waste) ===\n{ws}\n" if ws else ""
    prior = prior_findings()
    prompt = (f"{RUBRIC}{ws_block}\n\n=== ALREADY PROPOSED IN PRIOR RUNS (newest first) ===\n{prior}\n"
              f"=== END PRIOR ===\n\n=== {snapshot} ===\n\n=== DIGEST ===\n{digest}\n"
              f"\n=== END DIGEST ===\nWrite the report as markdown only.")
    try:
        r = subprocess.run(
            ["codex", "exec", "--skip-git-repo-check", "--sandbox", "read-only",
             "-c", "approval_policy=never", "-"],
            input=prompt, capture_output=True, text=True, timeout=MODEL_TIMEOUT,
        )
        out = r.stdout.strip()
        if r.returncode != 0:
            raise RuntimeError(f"codex exec exit {r.returncode}: {(r.stderr or '').strip()[:300]}")
        if not out:
            raise RuntimeError("codex exec produced an EMPTY report (no stdout)")
        return out
    except Exception as e:
        raise RuntimeError(f"LLM stage failed: {e}") from e


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--days", type=int, default=7)
    ap.add_argument("--deep", type=int, default=30)
    ap.add_argument("--no-model", action="store_true", help="digest only, skip GPT-5.5")
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args()

    if a.selftest:
        sys.exit(_selftest())

    digest = build_digest(a.days, a.deep)
    if not digest:
        print("no transcripts in window; nothing to do"); return

    if a.no_model:
        print(digest); return

    try:
        report = call_gpt55(digest, harness_snapshot())
    except Exception as e:
        report = f"## LLM STAGE FAILED: {e}\n\n_No model report this run. The deterministic digest below is intact._"
        sys.stderr.write(f"harness-coach: {e}\n")
    today = dt.date.today().isoformat()
    header = (f"# harness-coach — {today}\n"
              f"_propose-only. GPT-5.5 over the last {a.days} days of sessions. "
              f"Nothing was changed; you decide what to apply._\n\n")
    body = header + report + "\n\n---\n<details><summary>raw digest</summary>\n\n```\n" + digest + "\n```\n</details>\n"

    OUTDIR.mkdir(parents=True, exist_ok=True)
    out = OUTDIR / f"{today}.md"
    tmp = out.with_suffix(".md.tmp")
    tmp.write_text(body)
    os.replace(tmp, out)      # atomic — no half-written report
    print(f"wrote {out}")
    try:
        subprocess.run(["osascript", "-e",
            f'display notification "harness-coach report ready: {today}" with title "harness-coach"'],
            timeout=10)
        subprocess.run([str(Path(__file__).resolve().parent / "open-findings.sh"), str(out)], timeout=30)
    except Exception:
        pass


def _selftest() -> int:
    global OUTDIR
    old_outdir = OUTDIR
    try:
        with tempfile.TemporaryDirectory() as tmp:
            OUTDIR = Path(tmp)
            (OUTDIR / "2026-07-26.md").write_text("# New finding\n**2. Repeated finding\n")
            (OUTDIR / "2026-07-25.md").write_text("# Older finding\n**2. Repeated finding\n")
            (OUTDIR / "2026-07-24.md").write_text("# Oldest selected\n")
            (OUTDIR / "enforcement-audit-2026-07-08.md").write_text("# Excluded lowercase\n")
            (OUTDIR / "BUILD-BACKLOG-2026-07-08.md").write_text("# Excluded uppercase\n")
            selected = [p.name for p in _prior_reports()]
            selected_want = ["2026-07-26.md", "2026-07-25.md", "2026-07-24.md"]
            got = prior_findings()
            want = ("2026-07-26: # New finding\n2026-07-26: **2. Repeated finding\n"
                    "2026-07-25: # Older finding\n2026-07-24: # Oldest selected")
            ok = selected == selected_want and got == want
            print(f"selected -> {selected} (want {selected_want})")
            print(f"reports -> {got!r} (want {want!r})")
            OUTDIR = Path(tmp) / "empty"
            empty = prior_findings()
            ok &= empty == ""
            print(f"empty -> {empty!r} (want '')")
            print("PASS" if ok else "FAIL")
            return 0 if ok else 1
    finally:
        OUTDIR = old_outdir


if __name__ == "__main__":
    main()
