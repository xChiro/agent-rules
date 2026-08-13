---
workflow_id: WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW
trigger: manual
description: "Risk-selected project coverage gate recorded in the existing SDD artifact profile."
---

# Common SDD Coverage Gate Workflow

Run after Green/Refactor when selected by the risk matrix or a stricter local policy. L0 has no coverage gate. Do not create a coverage file merely to record `not_affected`.

## Threshold

- Applicable production changes require at least 90% aggregate statement/line coverage across the project production scope.
- The affected scope must not regress; critical L3 scope is at least 90% independently.
- Generated/third-party/framework glue exclusions require existing repository policy or explicit approval.
- Meaningful tests, not getters/constants/test-only padding, must produce the result.

## Execute

1. Discover the repository-native command and baseline; do not invent or estimate it.
2. Run affected test scopes independently and generate the complete relevant coverage report.
3. Record tool/version, command, scope, exclusions, project percentage, affected baseline/current percentage, and report path when retained.
4. If below threshold, identify missing behavior partitions, add focused tests, and reopen RED/Gate 3 if production must change.

Record evidence in L1 `change.md`, L2 `tasks.md`, or L3 `verification.md`. Documentation-only/non-production profiles record `coverage_scope: none` once in an existing artifact only when the workflow was actually selected.

## Done

- The applicable threshold passed and affected scope did not regress.
- Evidence is reproducible and stored without adding ceremonial files.
- Final review may proceed.
