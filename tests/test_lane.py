"""Chats sharing a folder each get their own handoff. Run: python3 tests/test_lane.py  (HOOKS_DIR=<dir> for another copy)"""
import json, os, subprocess, sys, tempfile, unittest

HOOKS = os.path.expanduser(os.environ.get("HOOKS_DIR") or os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "hooks"))


class Lane(unittest.TestCase):
    def setUp(self):
        t = tempfile.TemporaryDirectory(); self.addCleanup(t.cleanup)
        self.repo, self.job = os.path.join(t.name, "r"), os.path.join(t.name, "j")
        os.makedirs(os.path.join(self.repo, ".planning")); os.makedirs(self.job)
        subprocess.run(["git", "init", "-q", self.repo], check=True)
        for f, x in ((".northstar.md", "STAR"), (".now.md", "NOW: sharednow"), (".planning/CONTINUE.md", "sharedcont")):
            self.put(f, x)

    def put(self, f, x):
        with open(os.path.join(self.repo, f), "w") as h: h.write(x)

    def lane(self, name):
        with open(os.path.join(self.job, "lane"), "w") as h: h.write(name + "\n")

    def hook(self, name, **payload):
        env = {k: v for k, v in os.environ.items() if not k.startswith("CLAUDE") and k != "HARNESS_HOOKS"}
        env.update(CLAUDE_CODE_ENTRYPOINT="cli", CLAUDE_JOB_DIR=self.job, CLAUDE_PROJECT_DIR=self.repo)
        r = subprocess.run([sys.executable, os.path.join(HOOKS, name)], input=json.dumps({"session_id": "t", "cwd": self.repo, **payload}),
                           capture_output=True, text=True, cwd=self.repo, env=env, timeout=30)
        self.assertEqual(r.returncode, 0, r.stderr)
        return json.loads(r.stdout)["hookSpecificOutput"]["additionalContext"] if r.stdout else ""

    def clear(self): return self.hook("clear-resume.py", hook_event_name="SessionStart", source="clear")
    def prompt(self): return self.hook("northstar-inject.py", hook_event_name="UserPromptSubmit")
    def start(self): return self.hook("northstar-inject.py", hook_event_name="SessionStart")

    def test_no_lane_is_unchanged(self):
        self.assertIn("sharedcont", self.clear()); self.assertIn("sharednow", self.prompt())

    def test_own_lane_only(self):
        self.lane("litigio")
        self.put(".planning/CONTINUE-litigio.md", "minecont"); self.put(".now-litigio.md", "NOW: minenow")
        c, p, s = self.clear(), self.prompt(), self.start()
        self.assertIn("minecont", c); self.assertNotIn("sharedcont", c)
        self.assertIn("minenow", p); self.assertNotIn("sharednow", p)
        self.assertIn("CONTINUE-litigio.md", s); self.assertIn("minenow", s)

    def test_dot_names(self):
        self.lane("f2"); self.put(".planning/CONTINUE.f2.md", "dotcont")
        self.assertIn("dotcont", self.clear())

    def test_lane_without_file_warns(self):
        self.lane("x1"); c = self.clear()
        self.assertIn("sharedcont", c); self.assertIn("another chat", c)

    def test_bad_lane_ignored(self):
        for bad in ("../../etc", "a" * 1000, "a b", ""):
            self.lane(bad); c = self.clear()
            self.assertIn("sharedcont", c); self.assertNotIn("another chat", c)


if __name__ == "__main__":
    unittest.main()
