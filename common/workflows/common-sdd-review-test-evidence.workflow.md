---
workflow_id: WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW
trigger: manual
description: "Reusable human review gate for actual RED evidence before each affected layer GREEN."
---

# Common SDD Review Test Evidence Workflow

Invoke this workflow after Gate 2 whenever an affected scope reaches RED and before production changes for that scope. Invoke it as Gate 3-DOMAIN, Gate 3-APPLICATION, or Gate 3-BOUNDARY. Approval for one scope does not authorize a later layer. Final security review is a separate mandatory validation gate handled by `common-sdd-security-gate.workflow.md`.

Load `RULE-COMMON_TEST_FIRST_DEVELOPMENT` and `RULE-COMMON_TEST_ASSERTION_STRUCTURE`. Reject a test that uses the wrong level for the production responsibility, relies on manual QA as primary evidence, or places assertion APIs outside the test's `// Assert` section unless a documented repository/framework exception is approved.

## Preconditions

- Gate 1 approved the spec writes.
- Gate 2 approved starting RED.
- `gate_scope: domain | application | boundary` is recorded.
- The focused test for that scope exists and has a stable `TEST-*` ID.
- `test_type`, `test_layer`, optional `integration_scope`, level rationale, standalone command, and mapped production files are recorded.
- Prior required layer gates are `passed` or evidence-backed `not_affected`.
- The selected risk-profile artifact records the current behavior partition, risk level, and RED evidence fields.
- No production code was changed for the current scope.
- Any pre-RED harness files contain no production behavior and are listed explicitly.
- The test was run and the expected RED evidence was captured, or an explicit boundary exception is documented.

## Review Package

Show the user:

- Spec, User Story, requirement, scenario, task, track, and test IDs.
- Gate scope and the production layer this decision will authorize.
- Selected test type/layer/scope, why it is the lowest correct level, and the exact production files it may unlock.
- Exact test files and changed lines.
- Given/When/Then explanation of each test.
- BDD `Given/When/Then` behavior naming and the executable `// Arrange`, `// Act`, and `// Assert` sections, with exactly one physical-line SUT/use-case/public-boundary call in `// Act` and every assertion in `// Assert`.
- Commands executed and concise failure output.
- Why each failure demonstrates the intended missing behavior.
- Assertions, edge cases, happy path, and state/resource side effects covered.
- Hand-written stubs, fakes, spies, mocks, fixtures, local resources, and isolation strategy.
- The layer's `standalone_test_command`, `depends_on_test_layer: none`, owned mutable state, setup/cleanup, and proof that no earlier test layer prepared its process or state.
- For application scope, confirmation that doubles replace only outgoing application ports and contain no assertions or business rules.
- For `integration_scope: infrastructure`, confirmation that the test invokes the Application use case, uses the real adapter and owned local resource, and simulates only third-party APIs with WireMock or a small hand-written HTTP stub.
- Confirmation that no production file was changed before RED.
- Confirmation that manual or visual QA is supplemental or not applicable, never the primary evidence.
- Parallel-track ownership and files that must remain untouched.
- The concise RED/GREEN/BLUE entry in `change.md`, `tasks.md`, or L3 `verification.md`, including:
  - `RED`: test IDs, command, expected failure, and why the failure proves the missing behavior.
  - `GREEN`: the minimal production change and the passing command/result (complete after implementation).
  - `BLUE`: planned behavior-preserving production/test cleanup, value-object decision, `< 150` line inventory, design/architecture checks, and the final green result before final validation.

## Gate 3-<SCOPE>: Approve Test Evidence Before That Scope GREEN

Ask explicitly:

```text
The <domain|application|boundary> test evidence is written and RED.
May I modify production code for this scope and continue to Green?
```

Do not edit, generate, or refactor production code until the user approves.

If the user rejects the tests:

1. Record the feedback in the selected profile's evidence artifact.
2. Modify only the spec/test artifacts authorized by the feedback.
3. Rerun the relevant RED tests.
4. Show the updated evidence and ask again.

If the test passes before production code changes, investigate whether the behavior already exists, the assertion is weak, or the test is exercising the wrong boundary. Do not silently continue to Green.

If the test level is wrong, production already changed, the failure is caused by tooling/environment/fixture setup, or the requested production files exceed the recorded mapping, reject the gate and return to RED. A later test cannot retroactively legalize production-first work.

## Verification Record

Record in L1 `change.md`, L2 `tasks.md`, or L3 `verification.md`:

- Scoped Gate 3 name and request timestamp or history reference.
- User decision and any requested test changes.
- Test IDs, commands, expected failure reason, final RED result, and prior layer-gate status.
- Test type/layer/scope rationale, mapped production files, harness-only files, and manual-QA role.
- Standalone clean-state result plus combined-suite result; record shuffle/repeat evidence when risk requires it.
- The profile path and its RED section.
- Boundary exceptions and residual risk.

## Exit

After explicit approval, return to the owning SDD workflow at Green. This workflow does not implement production code and does not redefine the User Story or acceptance criteria.
