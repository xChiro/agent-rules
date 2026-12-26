#!/usr/bin/env python3
"""Exercise phase context selection through the actual local CLI."""
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "tools/context/build-phase-pack.py"


def run(*args):
    return subprocess.run([sys.executable, "-B", str(SCRIPT), *args],
                          capture_output=True, text=True, timeout=30)


class PhasePacksTest(unittest.TestCase):
    def fixture(self, directory):
        root = Path(directory) / "catalog with spaces"
        for name in ("common", "languages", "devin", "tools/context"):
            shutil.copytree(ROOT / name, root / name)
        return root

    def test_plan_selects_business_and_language_without_future_verification(self):
        result = run("--phase", "plan", "--language", "go", "--risk", "L2")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW", result.stdout)
        self.assertIn("RULE-GO_CLEAN_ARCHITECTURE", result.stdout)
        self.assertNotIn("## Source: WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW", result.stdout)
        self.assertIn("not authorization", result.stdout)

    def test_same_sources_are_not_loaded_twice(self):
        result = run("--phase", "implement", "--language", "go", "--risk", "L2",
                     "--extra", "RULE-COMMON_TEST_FIRST_DEVELOPMENT")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.count("## Source: RULE-COMMON_TEST_FIRST_DEVELOPMENT\n"), 1)

    def test_l3_verification_contains_security_and_critical_journeys(self):
        result = run("--phase", "verify", "--language", "go", "--risk", "L3")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("## Source: WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW", result.stdout)
        self.assertIn("## Source: WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW", result.stdout)
        self.assertIn("## Source: RULE-COMMON_TESTING_STRATEGY", result.stdout)

    def test_output_is_stable_and_an_unknown_id_returns_no_partial_pack(self):
        args = ("--phase", "implement", "--language", "go", "--risk", "L2")
        first, second = run(*args), run(*args)
        self.assertEqual(first.returncode, 0, first.stderr)
        self.assertEqual(first.stdout, second.stdout)
        rejected = run(*args, "--extra", "RULE-UNKNOWN_CANARY")
        self.assertNotEqual(rejected.returncode, 0)
        self.assertEqual(rejected.stdout, "")

    def test_missing_source_and_path_escape_fail_closed(self):
        with tempfile.TemporaryDirectory() as directory:
            root = self.fixture(directory)
            source = root / "common/rules/common-test-first-development.md"
            source.unlink()
            args = ("--root", str(root), "--phase", "implement", "--language", "go", "--risk", "L2")
            missing = run(*args)
            self.assertNotEqual(missing.returncode, 0)
            self.assertEqual(missing.stdout, "")
            external = Path(directory) / "outside.md"
            external.write_text("outside-canary")
            source.symlink_to(external)
            escaped = run(*args)
            self.assertNotEqual(escaped.returncode, 0)
            self.assertEqual(escaped.stdout, "")
            self.assertNotIn("outside-canary", escaped.stderr)

    def test_boundary_selects_actual_language_and_complete_source(self):
        result = run("--phase", "implement", "--language", "go", "--risk", "L2",
                     "--boundary", "http")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("## Source: RULE-GO_HTTP_INTEGRATION_TESTS\n", result.stdout)
        body = (ROOT / "languages/go/rules/go-http-integration-tests.md").read_text().rstrip()
        self.assertIn(body, result.stdout)
        self.assertNotIn("## Source: RULE-CSHARP_HTTP_INTEGRATION_TESTS", result.stdout)

    def test_l0_does_not_invent_an_implementation_or_coverage_gate(self):
        result = run("--phase", "implement", "--language", "go", "--risk", "L0")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("## Source: RULE-COMMON_CONCURRENT_FEATURE_WORK", result.stdout)
        self.assertNotIn("## Source: WORKFLOW-GO_SDD_IMPLEMENT_CHANGE", result.stdout)
        self.assertNotIn("## Source: WORKFLOW-COMMON_SDD_COVERAGE_GATE", result.stdout)

    def test_duplicate_catalog_and_tampered_metadata_reject_whole_pack(self):
        with tempfile.TemporaryDirectory() as directory:
            root = self.fixture(directory)
            path = root / "devin/catalog.tsv"
            original = path.read_text()
            path.write_text(original + original.splitlines()[1] + "\n")
            args = ("--root", str(root), "--phase", "plan", "--language", "go", "--risk", "L2")
            duplicate = run(*args)
            self.assertNotEqual(duplicate.returncode, 0)
            self.assertEqual(duplicate.stdout, "")
            path.write_text(original)
            source = root / "languages/go/rules/go-clean-architecture.md"
            source.write_text(source.read_text().replace("rule_id: RULE-GO_CLEAN_ARCHITECTURE",
                                                        "rule_id: RULE-GO_WRONG_ID"))
            tampered = run(*args)
            self.assertNotEqual(tampered.returncode, 0)
            self.assertEqual(tampered.stdout, "")

    def test_changed_source_invalidates_digest(self):
        with tempfile.TemporaryDirectory() as directory:
            root = self.fixture(directory)
            args = ("--root", str(root), "--phase", "plan", "--language", "go", "--risk", "L2")
            before = run(*args)
            source = root / "languages/go/rules/go-clean-architecture.md"
            source.write_text(source.read_text() + "\nUpdated canonical requirement.\n")
            after = run(*args)
            self.assertEqual(before.returncode, 0, before.stderr)
            self.assertEqual(after.returncode, 0, after.stderr)
            self.assertNotEqual(before.stdout, after.stdout)
            before_hash = next(line for line in before.stdout.splitlines()
                               if line.startswith("Content SHA256:"))
            after_hash = next(line for line in after.stdout.splitlines()
                              if line.startswith("Content SHA256:"))
            self.assertNotEqual(before_hash, after_hash)
            self.assertIn("Updated canonical requirement.", after.stdout)


if __name__ == "__main__":
    unittest.main()
