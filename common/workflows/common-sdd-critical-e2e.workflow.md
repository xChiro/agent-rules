---
workflow_id: WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW
trigger: manual
description: "Gherkin-backed end-to-end verification for critical user journeys and public trust boundaries."
---

# Common SDD Critical E2E Workflow

Use this workflow for every L3 change. Any spec that identifies a critical journey—login, authorization, tenant isolation, payments, destructive operations, migrations, data recovery, or a multi-step workflow whose failure materially harms users—must classify that scope as at least L3 before execution.

## Contract

- The active change's delta defines the business-readable behavior and scenarios.
- Each critical scenario maps to a stable `SCN-*` and one or more `TEST-*` executable tests.
- The test enters through the real actor-visible or public boundary selected by the repository. Execution technology belongs in the language/service adapter, not in the business scenario.
- Reuse the repository's established acceptance runner; do not introduce a second execution model for the same behavior.
- Gherkin is executable acceptance evidence; the active delta is approved intent, and L3 `verification.md` records results.

## Named HBK Web App frontend-only route

The critical-E2E gate still runs for every L3 change. Only HBK Web App (`hbk-web-app`) may use its owner-approved `CAP-release-verification` frontend-only route when the repository has no established browser E2E suite, the change affects only the web client or its tooling, and it introduces no backend production or new identity, authorization, secret, or API trust boundary. Document the absence of a browser runner, the owner approval, the affected actor-visible scenarios, and why their changed executable unit/component tests are the closest available boundary. Preserve the L3 mutation gate with survivor dispositions, applicable production coverage, security-owner review, and independent review. Do not create a placeholder E2E file, report an E2E pass, or claim that component tests prove server authorization.

If any condition is absent, including a backend-including L3 change or a newly altered privilege or secret boundary, use the real public-boundary critical journey below; an unavailable environment remains a blocker, not an implicit exception. This named route does not apply to other repositories or waive any other L3 gate.

## Phase 1 — Plan

Apply `RULE-COMMON_TESTING_STRATEGY`: critical processes, success cases and
important edge/failure cases with a clear observable oracle. Integration/E2E
have no numeric coverage target; Domain's >=90% requirement uses unit tests only.

Record:

- actor, journey, risk level, and trust boundaries;
- Given/When/Then scenario IDs and non-regression scenarios;
- actor, locale, tenant, identity, and business-state fixtures;
- local or test environment dependencies and isolation;
- cleanup, evidence capture, sensitive-data redaction, timeout, and retry policy.

## Phase 2 — RED

For the named frontend-only route, map changed executable unit/component tests to the approved actor-visible scenarios and preserve their standalone RED or existing-behavior GREEN characterization and test-first gates. Record that no E2E runner or E2E result exists; do not label component evidence as E2E.

- Apply `RULE-COMMON_TEST_ASSERTION_STRUCTURE`; keep all assertion APIs in the test's `// Assert` section.
- Apply `RULE-COMMON_TEST_LAYER_ISOLATION`; the critical boundary owns its environment and state and cannot require a unit or component test to prepare it.
- Add or update the critical Gherkin scenario after the single plan approval.
- Implement the smallest executable E2E test for the scenario.
- Run it and capture a meaningful RED result before production behavior changes whenever the harness supports it.
- If the test cannot be RED first because the existing journey is already green, record a characterization baseline and explain the exception.

## Phase 3 — GREEN And Verification

For the named frontend-only route, independently run the mapped unit/component checks and review actual mutation, production-coverage, security, and independent-review outcomes before marking this gate satisfied. Record the missing real-route and backend-authorization evidence as explicit limits in `verification.md`.

- Run the real flow through the public boundary.
- Assert user-visible outcome, authorization/tenant behavior, persisted side effects, emitted events, and recovery behavior when relevant.
- Do not assert private structure or interaction mechanics; assert the actor-visible outcome and business invariants.
- Run the selected critical scenarios in the repository's established integration or browser acceptance runner after unit, boundary integration, security, and mutation evidence.
- Record results, artifacts, environment, repeat count, and residual risk in `verification.md`.

This gate does not create a third backend runtime suite or CI test job. Backend critical scenarios remain in the canonical `integration` suite; a browser acceptance runner remains a separate quality gate only when the repository already owns that execution model.

## Failure Policy

- A flaky E2E test is not silently retried into success; classify the cause and protect it with deterministic setup or a documented exception.
- Never weaken a scenario, remove an assertion, or broaden authorization to make the suite green.
- Critical E2E failures block final validation.
