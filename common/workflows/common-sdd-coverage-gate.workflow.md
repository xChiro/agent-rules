---
workflow_id: WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW
trigger: manual
description: "Verify Domain coverage from unit-only counters and the integration/E2E process plan."
---

# Common SDD Coverage Gate Workflow

Run after GREEN/BLUE when selected by risk. L0 needs no percentage report.
Apply `RULE-COMMON_TESTING_STRATEGY`, the single owner of thresholds and plans.

## Execute

1. Discover actual Domain production packages/classes and the native unit-only
   coverage command. Keep Application, integration and E2E counters separate.
2. For affected Domain, require >=90% Domain production coverage from unit tests
   and no unexplained affected Domain regression. Record scope, baseline/current,
   exclusions, tool/version, command and uncovered invariants in the existing artifact.
3. If Domain is unaffected, record that scope and reason; do not fabricate a report.
4. Review the integration/E2E scenario matrix: critical processes, success cases,
   selected important edge/failure cases, real boundary, oracle, isolated fixtures,
   executable command and actual result. No percentage target applies to these suites.
5. Missing critical evidence, failed tests and unavailable environments block the
   affected gate. A high merged project percentage does not clear those failures.

## Done

Domain unit evidence and applicable integration/E2E process evidence satisfy their
own contracts. Keep results once in the risk-profile artifact, without extra files
or tests solely to raise a project-wide number. Reopen RED if a real defect requires
production changes; never loosen an acceptance scenario to satisfy a metric.
