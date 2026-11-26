#!/usr/bin/env python3
"""Exercise canonical routing, global discovery paths, updates, and collisions."""
import importlib.util
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("devin_generator", ROOT / "tools/devin/generate-skills.py")
generator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generator)


class DevinSkillsTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="agent-rules-devin-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve() / "checkout with spaces"
        for name in ("common", "languages", "devin", "tools/devin"):
            shutil.copytree(ROOT / name, self.root / name)
        self.destination = Path(self.temp.name) / "user skills"

    def run_tool(self, name, *args, success=True):
        result = subprocess.run([sys.executable, "-B", str(self.root / "tools/devin" / name), *args],
                                text=True, capture_output=True)
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        return result

    def test_all_sources_have_native_routes_and_readable_links(self):
        rows = (self.root / "devin/catalog.tsv").read_text().splitlines()[1:]
        workflows = list(self.root.glob("common/workflows/*.workflow.md"))
        workflows += list(self.root.glob("languages/*/workflows/*.workflow.md"))
        routes = [row.split("\t") for row in rows]
        self.assertEqual(sum(identity.startswith("WORKFLOW-") for identity, _, _ in routes), len(workflows))
        for identity, name, source in routes:
            canonical = self.root / source
            self.assertIn(identity, canonical.read_text())
            if name == "-":
                continue
            skill = self.root / "devin/skills" / name / "SKILL.md"
            text = skill.read_text()
            self.assertIn(f"name: {name}\n", text)
            self.assertIn(identity, text)
            for link in re.findall(r"\]\((\.\.?/[^)]+)\)", text):
                self.assertTrue((skill.parent / link).is_file(), link)
            self.assertEqual(set(generator.metadata(skill)), {"name", "description"})

    def test_shared_profiles_and_coordinator_have_no_project_names(self):
        shared = list(self.root.glob("devin/agents/*.md"))
        shared.append(self.root / "common/workflows/common-sdd-portfolio-change.workflow.md")
        shared.append(self.root / "common/workflows/common-sdd-implement-change.workflow.md")
        for path in shared:
            content = path.read_text().lower()
            for project in ("hbk", "orgradio", "org-radio", "biaani"):
                self.assertNotIn(project, content, str(path))

    def test_install_is_idempotent_and_resolves_canonical_sources(self):
        self.run_tool("install-global.py", "--skills-dir", str(self.destination))
        unrelated = self.destination / "personal-skill"
        unrelated.mkdir()
        (unrelated / "SKILL.md").write_text("Personal instructions")
        self.run_tool("install-global.py", "--skills-dir", str(self.destination))
        self.run_tool("install-global.py", "--skills-dir", str(self.destination), "--check")
        installed = self.destination / "common-sdd-spec/SKILL.md"
        real = installed.resolve()
        self.assertEqual(real.parents[3], self.root)
        self.assertTrue((real.parent / "../../../common/workflows/common-sdd-spec.workflow.md").is_file())
        self.assertEqual((unrelated / "SKILL.md").read_text(), "Personal instructions")
        installed_agent = self.destination.parent / "agents/portfolio-security.md"
        self.assertEqual(installed_agent.resolve(), self.root / "devin/agents/portfolio-security.md")

    def test_conflicts_are_detected_before_any_installation(self):
        conflict = self.destination / "web-implement-frontend-change"
        conflict.mkdir(parents=True)
        (conflict / "SKILL.md").write_text("Do not replace")
        self.run_tool("install-global.py", "--skills-dir", str(self.destination), success=False)
        self.assertEqual(list(self.destination.iterdir()), [conflict])
        self.assertEqual((conflict / "SKILL.md").read_text(), "Do not replace")

    def test_stale_generation_fails_verification_then_refreshes(self):
        source = self.root / "common/workflows/common-sdd-spec.workflow.md"
        source.write_text(source.read_text().replace('description: "', 'description: "Updated ', 1))
        self.run_tool("generate-skills.py", "--check", success=False)
        self.run_tool("generate-skills.py")
        self.run_tool("generate-skills.py", "--check")
        generated = self.root / "devin/skills/common-sdd-spec/SKILL.md"
        self.assertTrue(generator.metadata(generated)["description"].startswith("Updated "))

    def test_live_procedures_update_without_duplicate_bodies(self):
        self.run_tool("install-global.py", "--skills-dir", str(self.destination))
        source = self.root / "common/workflows/common-sdd-spec.workflow.md"
        source.write_text(source.read_text() + "\nNew canonical gate\n")
        real = (self.destination / "common-sdd-spec/SKILL.md").resolve()
        self.assertIn("New canonical gate", (real.parent / "../../../common/workflows/common-sdd-spec.workflow.md").read_text())
        self.run_tool("generate-skills.py", "--check")

    def test_generator_preserves_unmanaged_files(self):
        custom = self.root / "devin/skills/custom/SKILL.md"
        custom.parent.mkdir()
        custom.write_text("Custom skill")
        self.run_tool("generate-skills.py", success=False)
        self.assertEqual(custom.read_text(), "Custom skill")


if __name__ == "__main__":
    unittest.main()
