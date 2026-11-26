---
workflow_id: WORKFLOW-COMMON_SDD_REFACTOR_UNIT_TESTS_WORKFLOW
trigger: manual
description: "Refactor backend unit tests and frontend unit/component/page tests while preserving behavior, ATDD evidence, and isolation."
---

# Common SDD Refactor Unit Tests Workflow

Use this tool for `tests/unit/`, the repository's equivalent Domain/Application unit-test scope, or frontend unit-level component, page, route, hook, and service tests. Load `common-sdd-refactor-lifecycle.workflow.md` and `common-test-assertion-structure.md`; use the language-specific test rules and applicable React/Web workflow as stricter constraints.

This is mandatory BLUE for test code: preserve behavior while improving readability, isolation, ownership, and test architecture. Keep every maintained test/helper file `< 150` physical lines; exactly 150 fails.

Backend unit tests cover only Domain and Application behavior. Frontend tests exercise their public UI/hook/service boundary without becoming a backend runtime suite. Do not use this tool for real HTTP, database, messaging, cache, storage, cloud SDK, adapter, DI, or composition behavior; route those tests to the integration or HTTP/public-boundary refactor tool.

## Mandatory Test Contract

- Preserve the business behavior, `TEST-*` mapping, Given/When/Then meaning, and observable outcomes. Never weaken an assertion or rewrite a scenario to make a refactor pass.
- Every test has exact `// Arrange`, `// Act`, and `// Assert` sections. `Arrange` creates fresh data/dependencies and has no assertions.
- `Act` contains exactly one executable statement on one physical line, and that statement executes the layer-appropriate SUT: Domain object/policy, Application use case, component/page/route interaction, hook, or service. It may not call a builder, fixture, helper, state read, assertion, or second behavior.
- `Assert` contains all assertion/failure APIs and observes return values, errors, state transitions, events, or meaningful outgoing-port interactions.
- Use Object Mothers, Test Data Builders, focused SUT factories, and scoped fixtures. Helpers return data/errors/state and never assert or contain business policy.
- Keep Domain/Application test names, fixtures, doubles, SUT factories, and file/package names provider-neutral. Tests describe business capabilities; provider-specific names belong to the outer adapter/infrastructure test scope.
- Use real Domain values. Application doubles are small hand-written doubles only for outgoing Application-owned ports. Do not add mocking libraries, generated mocks, or mock frameworks.
- Frontend tests assert user-observable rendering, accessibility, state, navigation, or service results; they do not assert private component state or implementation calls. Use only project-approved boundary substitutes for browser or network dependencies.
- In Go, apply `RULE-GO_TEST_ASSERTIONS`: use `testing` plus Testify assert/require, use `require.NoError(t, err)` before dependent checks, and replace manual assertion branches with direct library assertions in `// Assert`.

## Execution

1. Show the unit-level test refactor plan, affected behavior/actor/use case, test files, non-goals, and verification commands; obtain the parent lifecycle plan approval, or reuse it for an exact approved cleanup scope.
2. Update the selected profile's tasks and `TEST-*` mapping; add routing only when conditional. Edit tests under the existing plan approval without another human prompt.
3. Run the applicable standalone Domain, Application, or frontend test command and record current behavior and isolation evidence.
4. Refactor one test concern at a time: names, AAA sections, duplicated data setup, Mother/Builder ownership, SUT factory wiring, double scope, assertion clarity, or test-layer isolation.
5. Run the focused test after every change, then the applicable standalone backend or frontend scopes, race/repeat/shuffle checks when supported, and the full project regression.
6. Re-run the clean-up gate and verify no infrastructure dependency, hidden assertion, shared mutable state, test-order dependency, or behavior expectation changed.

## Done

- Only the routed backend or frontend unit-level test scope was changed.
- Every test follows Given/When/Then plus exact AAA, with one SUT execution in `Act`.
- Tests are deterministic, isolated, readable, and use only permitted hand-written doubles.
- Unit/component evidence and all spec/verification artifacts converge.
