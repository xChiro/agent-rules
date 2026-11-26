---
workflow_id: WORKFLOW-COMMON_SDD_REFACTOR_HTTP_TESTS_WORKFLOW
trigger: manual
description: "Refactor HTTP and equivalent public-boundary integration tests through the real entry point, composition root, and local infrastructure."
---

# Common SDD Refactor HTTP And Public-Boundary Tests Workflow

Use this tool for `tests/integration/http/`, the repository's equivalent HTTP integration scope, or the canonical public-entry scope used by a message, worker, or CLI system. Load `common-sdd-refactor-lifecycle.workflow.md`, `common-test-layer-isolation.md`, and `common-test-data-and-double-patterns.md`; load `common-http-integration-harness.md` only for HTTP.

This is mandatory BLUE for public-boundary test code. Preserve behavior and Clean Architecture while keeping each maintained test/helper file `< 150` physical lines; exactly 150 fails.

## Mandatory Public-Boundary Contract

- The test enters through the real public HTTP, message, worker, or CLI boundary and uses the real composition root, Application use case, adapters, and locally managed infrastructure. HTTP sends a real request through the router/server or API Gateway/Lambda harness.
- Do not bypass the public entry by calling a controller, handler, Lambda function, use case, repository, or adapter directly.
- Do not replace owned databases, queues, caches, storage, adapters, or composition wiring with mocks. Simulate only third-party APIs using WireMock or a small hand-written HTTP stub; never add mocking libraries or generated mocks.
- Define the ATDD/BDD scenario and executable public-boundary RED before changing routing, delivery, infrastructure, DI, schema, or composition production code. Preserve the public contract during a behavior-preserving refactor.
- Apply exact `// Arrange`, `// Act`, and `// Assert` sections. `Arrange` owns fresh input, real resources, readiness, seed, and cleanup without assertions; `Act` contains exactly one physical-line public-boundary interaction; `Assert` contains all output and observable side-effect assertions.
- Keep exhaustive business-rule partitions in Domain/Application unit tests. Boundary tests prove entry routing, serialization/parsing, auth/session context, mapping, DI, persistence wiring, and error contracts.

## Execution

1. Show the refactor plan, public entry, actor, scenario, real resources, third-party simulator, isolation, cleanup, non-goals, and commands; obtain the parent lifecycle plan approval, or reuse it for an exact approved cleanup scope.
2. Update the selected profile's `TEST-*` mapping and tasks; add routing only when conditional. Edit tests or mapped outer production within the existing plan approval; pass any required scoped technical check first.
3. Run the baseline public-boundary integration command from a clean process and capture readiness, schema/migration, seed, diagnostics, and cleanup evidence.
4. Refactor one test concern at a time: input/request builder, Object Mother, SUT/public client factory, fixture lifecycle, readiness, WireMock scenario, assertion grouping, output/response contract, or isolation.
5. Run the focused boundary test after every change, then the complete public-entry scope, relevant infrastructure scope, core unit regression, and applicable architecture/coverage/security gates.
6. If the refactor requires changing business behavior, a public contract, authorization, schema semantics, or use-case responsibility, stop and route to SDD spec evolution.

## Done

- The test enters through the real public boundary and preserves the real composition path.
- The test follows BDD and exact AAA with one public-boundary interaction in `Act`.
- Local infrastructure remains real, third parties use only controlled WireMock/hand-written stubs, and cleanup is deterministic.
- Public contract, traceability, isolation, and regression evidence are verified.
