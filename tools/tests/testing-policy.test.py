#!/usr/bin/env python3
"""Guard the owner's coverage scope and meaningful process-test requirements."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[2]


class TestingPolicyTest(unittest.TestCase):
    def test_domain_unit_threshold_and_process_plan_have_one_owner(self):
        source = (ROOT / "common/rules/common-testing-strategy.md").read_text()
        for clause in ("Domain", "90%", "unit tests", "critical processes",
                       "success", "edge", "oracle", "integration", "E2E"):
            self.assertIn(clause, source)
        self.assertIn("No numeric coverage threshold", source)
        self.assertIn("cannot compensate", source)

    def test_coverage_workflow_does_not_restore_project_wide_percentage(self):
        source = (ROOT / "common/workflows/common-sdd-coverage-gate.workflow.md").read_text()
        self.assertIn("RULE-COMMON_TESTING_STRATEGY", source)
        self.assertNotIn("across the project production scope", source)
        self.assertIn("unit-only", source)

    def test_domain_percentage_cannot_be_satisfied_by_integration(self):
        source = (ROOT / "common/rules/common-testing-strategy.md").read_text()
        self.assertIn("Do not merge integration or E2E counters", source)
        self.assertIn("domain: not_affected", source)


if __name__ == "__main__":
    unittest.main()
