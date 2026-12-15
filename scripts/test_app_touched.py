import os
import subprocess
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "app-touched")


def touched(*names):
    """Whether a change to these files needs the app tested on a Mac."""
    done = subprocess.run([SCRIPT], input="".join(n + "\n" for n in names), capture_output=True, text=True, check=True)
    return {"true\n": True, "false\n": False}[done.stdout]


class AppTouchedTests(unittest.TestCase):
    def test_what_a_tradition_holds_is_tested_on_linux(self):
        for name in ["Packs/Greek/Stories/theseus.story", "Packs/Norse/Sources/Serpent.swift", "Packs/Japanese/Narration/kaguya.m4a",
                     "Packs/Greek/Tests/FingerprintTests.swift", "Packs/Maori/Motifs/fern.motif", "Packs/Checks/PackRules.swift",
                     "Packs/Tools/loom-preview/main.swift", "Packs/coverage-floor.txt"]:
            self.assertFalse(touched(name), name)

    def test_neither_documents_nor_developer_tools_are_in_the_app(self):
        for name in ["docs/workflow.md", "README.md", "Packs/Greek/README.md", "checklist/index.html", "scripts/narrate", "LICENSE",
                     ".github/pull_request_template.md", ".github/ISSUE_TEMPLATE/config.yml", ".claude/settings.json", ".githooks/pre-push",
                     "LoomKit/Tests/LoomKitTests/NightTests.swift"]:
            self.assertFalse(touched(name), name)

    def test_the_app_and_what_it_is_built_on_need_a_mac(self):
        for name in ["Spindle/Screens/HomeView.swift", "SpindleTests/HomeModelTests.swift", "project.yml", "Config/Base.xcconfig",
                     "LoomKit/Sources/LoomKit/Weaver.swift", "LoomKit/Package.swift", "Packs/Package.swift", "Packs/Registry/Packs.swift",
                     ".github/workflows/ci.yml", "scripts/app-touched"]:
            self.assertTrue(touched(name), name)

    def test_anything_unknown_needs_a_mac(self):
        self.assertTrue(touched("Widget/Widget.swift"))

    def test_one_such_file_among_many_is_enough(self):
        self.assertTrue(touched("docs/workflow.md", "Packs/Greek/Stories/echo.story", "Spindle/App.swift"))
        self.assertFalse(touched("docs/workflow.md", "Packs/Greek/Stories/echo.story"))
        self.assertFalse(touched())


if __name__ == "__main__":
    unittest.main()
