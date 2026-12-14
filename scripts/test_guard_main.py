"""Tests for scripts/guard-main, with a stand-in for gh that records its calls."""
import json, os, stat, subprocess, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
RULES = json.load(open(os.path.join(HERE, "..", ".github", "ruleset-main.json")))

STAND_IN = """#!/bin/sh
echo "$*" >> "$GH_LOG"
case "$*" in
  *"-X POST"*|*"-X PUT"*) [ -n "$GH_REFUSE" ] && { echo refused >&2; exit 1; }; echo '{"id": 7}' ;;
  *) cat "$GH_LIST" ;;
esac
"""


def run(existing, refuse=False):
    with tempfile.TemporaryDirectory() as d:
        gh = os.path.join(d, "gh")
        open(gh, "w").write(STAND_IN)
        os.chmod(gh, os.stat(gh).st_mode | stat.S_IEXEC)
        listing, log = os.path.join(d, "list.json"), os.path.join(d, "log")
        json.dump(existing, open(listing, "w"))
        open(log, "w").close()
        env = dict(os.environ, PATH=d + os.pathsep + os.environ["PATH"], GH_LOG=log, GH_LIST=listing,
                   GH_REFUSE="1" if refuse else "", GITHUB_REPOSITORY="someone/somewhere")
        done = subprocess.run([os.path.join(HERE, "guard-main")], env=env, capture_output=True, text=True)
        return done, open(log).read().splitlines()


class GuardMain(unittest.TestCase):
    def test_it_adds_the_rules_where_there_are_none(self):
        done, calls = run([{"id": 3, "name": "something else"}])
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(len(calls), 2)
        self.assertIn("-X POST repos/someone/somewhere/rulesets --input .github/ruleset-main.json", calls[1])

    def test_it_replaces_the_rules_already_there(self):
        done, calls = run([{"id": 3, "name": "something else"}, {"id": 12, "name": RULES["name"]}])
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("-X PUT repos/someone/somewhere/rulesets/12 --input .github/ruleset-main.json", calls[1])
        self.assertFalse(any("POST" in c for c in calls))

    def test_it_fails_when_github_refuses(self):
        done, _ = run([], refuse=True)
        self.assertNotEqual(done.returncode, 0)

    def test_the_rules_name_the_checks_ci_runs(self):
        ci = open(os.path.join(HERE, "..", ".github", "workflows", "ci.yml")).read()
        checks = next(r for r in RULES["rules"] if r["type"] == "required_status_checks")
        for check in checks["parameters"]["required_status_checks"]:
            self.assertIn("name: " + check["context"], ci)


if __name__ == "__main__":
    unittest.main()
