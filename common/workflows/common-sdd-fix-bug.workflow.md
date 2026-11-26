---
workflow_id: WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW
trigger: manual
description: "Classify and fix defects through a risk-scaled active delta against the owning canonical capability."
---

# Common SDD Fix Bug Workflow

Use this workflow for reported defects. It owns reproduction and classification, then routes production/spec-contract fixes through the normal active-change lifecycle. A bug is a change to a capability, not a new permanent feature spec.

Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT` to every production regression partition.

## Phase 0: Diagnose Read-Only

Reproduce the report when possible and classify it as:

- production defect;
- canonical spec-contract defect;
- test/harness defect;
- flaky/environment/resource defect;
- duplicate or non-reproducible report.

Read `specs/index.md`, the owning canonical capability, relevant current code/tests, and only the latest relevant archived change. Identify expected/actual behavior, impact, root-cause hypotheses, risk L1–L3, stop conditions, and the narrowest regression boundary.

Non-production classifications may require only test/harness or operational work. Do not invent a product delta when canonical behavior remains correct and production does not change.

## Phase 1: Approve Complete Defect Plan And Regression Tests

For a production or contract defect, propose:

- `canonical_action: modify` for the existing capability, or `create` only when no capability owns the behavior;
- `change_action: compact_change` for L1 or `create_delta` for L2/L3;
- the risk-scaled artifacts from `RULE-COMMON_SDD_SPEC_STRUCTURE`;
- expected/actual behavior, regression requirement/scenario, likely root cause, non-goals, tests, risks, and rollback;
- conditional routing, parallel, handoff, and context triggers.

Ask once for approval of the active change, regression test plan, mapped fix scope and verification. The approved plan authorizes RED, the technical test-evidence check, GREEN/BLUE and final checks without further intermediate prompts. Do not modify the canonical spec during diagnosis; final consolidation is reviewed at the end.

## Phase 2: Anchor The Regression

After approval:

- L1 records defect analysis, compact canonical delta, tasks, mapping, and evidence in `change.md`;
- L2 records analysis in `change.md`, corrected behavior in `delta.md`, root-cause/design in `design.md`, and test-first work/evidence in `tasks.md`;
- L3 adds governed traceability, verification, security, and rollout evidence.

Use stable `BUG-*`, `REG-*`, `REQ-*`, and `TEST-*` identifiers when independent reference adds value. Do not create `bug-report.md` merely to duplicate `change.md`.

## Phase 3: Regression RED And Technical Gate 3

Define one regression partition at the lowest owning level:

1. prove current production fails for the expected behavioral reason;
2. confirm production remains unchanged;
3. pass the matching scoped technical Gate 3 check;
4. implement the smallest root-cause fix only in mapped files;
5. make the regression GREEN, then complete mandatory BLUE for mapped production and test code while green.

For backend slices with affected Application behavior, proceed Application RED -> demanded Domain RED/GREEN/BLUE -> Application GREEN/BLUE/core gate -> Boundary -> Infrastructure -> Interface -> Composition. For Domain-only defects, record `application: not_affected` and reproduce at Domain directly. Add a public-boundary regression before affected outer production. Never weaken an existing test or canonical requirement to make the bug disappear.

## Phase 4: Verify Root Cause And Risk

Run focused regression, neighboring behavior, relevant unit/component and integration suites, build/lint/typecheck, and risk-selected documentation, clean-up, security, coverage, mutation, E2E, performance, and rollback checks.

Confirm:

- the regression fails on the pre-fix behavior and passes on the final behavior;
- the root cause, not only the symptom, was removed;
- unaffected canonical behavior remains green;
- no broader behavior change escaped the approved delta.

## Phase 5: Consolidate The Correction

Invoke `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`. After explicit approval, invoke `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW` to:

- merge the corrected requirement/scenario into the stable canonical capability;
- update `specs/index.md`;
- archive the complete defect change under `specs/changes/archive/<YYYY>/`;
- leave no active duplicate;
- conditionally update AI context only for `context_scope: existing | initialize`.

Git plus the archived defect preserve the old and corrected behavior. Do not create a second permanent feature folder or rewrite history to conceal the defect.

## Stop Conditions

Stop and return to approval when reproduction contradicts the report, risk rises, root cause crosses an unapproved boundary, expected behavior is ambiguous, or the required fix changes another capability.

## Done

- Defect classification and regression evidence are reproducible.
- The canonical capability states corrected current behavior.
- The archived change explains actual/expected behavior, root cause, tests, fix, and residual risk.
- Artifact count matches risk; conditional operational artifacts exist only when used.
