---
rule_id: RULE-COMMON_INSIDE_OUT_DEVELOPMENT
trigger: model_decision
description: "Mandatory Application-first TDD, demand-driven Domain cycles, and core-before-outer layer gates for backend behavior changes."
---

# Common Inside-Out Development

Backend implementation starts with the Application use case, then develops Domain policy demanded by that use case. BDD specifies the actor-visible contract first; the Application/Domain core is completed before executable public-boundary RED and outer production. Development order does not change compile-time dependencies: Application depends on Domain, and Domain never depends on Application.

Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT` and `RULE-COMMON_TEST_LAYER_ISOLATION`. The test-first rule locks every production scope until the appropriate executable RED exists and is approved. The sequence below controls when production layers open; it never permits one test layer to depend on another test layer's execution, fixtures, process, or mutable state.

## Acceptance Specification Is Not Boundary Implementation

- Write or evolve User Stories and abstract Given/When/Then scenarios before implementation planning.
- Define REST, event, CLI, or UI contracts in the spec before production code when the behavior exposes that boundary.
- Start executable implementation with Application RED and hand-written outgoing-port doubles; derive any new Domain work from that failing use-case behavior.
- When outer production is affected, create executable HTTP/message/UI boundary RED only after the affected core is green and before implementing those outer layers; otherwise keep existing boundary evidence GREEN and mark the scope `not_affected`.
- A test that cannot compile because the next type or boundary is intentionally absent is valid RED only when the failure is narrow, expected, and recorded.

## Mandatory Development Sequence

For every backend behavior slice, frame the business behavior without prebuilding its model, then execute only the affected layers in this order:

1. **Domain model and business policy**: identify the business capability/bounded context, ubiquitous terms, policy owner (aggregate, entity, value object, or domain service), invariants, state transitions, domain events, and counterexamples. Record `domain: not_affected` only when the behavior is genuinely orchestration or an outer concern.
2. **Scope map**: derive the technical map from that model; mark `domain`, `application`, `boundary`, `infrastructure`, `interface`, and `composition` as `affected` or `not_affected`, with a reason.
3. **Application RED first**: write the smallest use-case test and hand-written doubles for required outgoing ports. Record the expected Application-owned contracts and missing behavior; do not pre-create production ports or Domain types to make the test compile. A narrow, recorded missing-symbol failure is valid RED.
4. **Gate 3-APPLICATION**: review the actual Application RED before any mapped Application production changes. This technical check does not unlock Domain production.
5. **Demand-driven Domain RED**: when the use case requires a new or changed invariant, value object, entity transition, or domain service rule, keep the Application task open and write the smallest focused Domain test using real domain values.
6. **Gate 3-DOMAIN**: review that Domain RED before Domain production changes.
7. **Domain GREEN then BLUE**: implement only the policy demanded by the Application behavior, then refactor production and tests while green. Put validation/invariants in meaningful value objects; keep Domain free of Application and all outer dependencies.
8. **`LAYER-GATE-DOMAIN`**: focused Domain tests remain green after BLUE, dependency direction is clean, and every changed maintained source/test file is below 150 physical lines. The pending Application test may still be RED; run Domain independently.
9. **Application GREEN then BLUE**: implement the minimum orchestration against domain types and application-owned ports, then refactor production and tests while green. Keep one command/query behavior per port and remove provider or SDK language from the core.
10. **`LAYER-GATE-APPLICATION`**: domain/application unit tests remain green after BLUE; the core has no outer-layer dependency and changed maintained source/test files are below 150 physical lines. This is the core gate and blocks all new outer production code.
11. **Conditional Boundary RED**: only when `boundary`, `infrastructure`, `interface`, or `composition` is affected, create the executable acceptance test at the approved HTTP, message, CLI, or UI boundary.
12. **Gate 3-BOUNDARY**: only for affected outer production, review the actual boundary RED before outer production changes.
13. **`LAYER-GATE-BOUNDARY-RED`**: the failure proves missing wiring or I/O behavior, not missing core policy.
14. **Infrastructure GREEN then BLUE**: implement only the required adapters for application-owned ports, then refactor adapter and infrastructure-test code while green.
15. **`LAYER-GATE-INFRASTRUCTURE`**: adapters translate and perform I/O without owning business policy.
16. **Interface GREEN then BLUE**: implement thin delivery adapters, then refactor delivery and boundary-test code while green; validation/mapping stays at the boundary and business policy stays inward.
17. **`LAYER-GATE-INTERFACE`**: delivery code contains no domain decisions and depends inward.
18. **Composition GREEN then BLUE**: add module-owned wiring last, then refactor composition/contract-test code while green; the executable root only aggregates modules.
19. **`LAYER-GATE-COMPOSITION`**: the real composition root is complete and the boundary test is green through required local resources.
20. **Final cross-scope BLUE and gates**: verify production and tests together for naming, duplication, value-object ownership, `< 150` physical lines, Clean Architecture, SOLID, CQRS, and test isolation; then run the full affected suites plus security, coverage, documentation, clean-up, mutation, and E2E gates selected by the spec.

At every Domain, Application, and Boundary gate, run that layer's documented standalone command from clean state before the combined verification command.

Application-owned ports are part of the core; the `interface` layer above means delivery/transport adapters, not those ports.

## Waves And Task Dependencies

- Wave 1 opens Application RED for the use case and its required ports. Never put a Domain implementation wave before an affected Application use case.
- Wave 2 completes only the Domain RED/GREEN/BLUE cycles demanded by that Application RED, with their own Gate 3 and `LAYER-GATE-DOMAIN`.
- Resume the original Application task for GREEN/BLUE and `LAYER-GATE-APPLICATION`; do not mark Application complete or its core gate passed while required Domain behavior is missing.
- Domain work depends on the recorded Application RED, not on `LAYER-GATE-APPLICATION`. Application completion depends on the required Domain gate; distinguish start and completion dependencies to avoid a cycle.
- Do not duplicate invariants in Application or fake Domain objects to force an early GREEN. Only outgoing Application ports receive hand-written doubles.
- Reuse existing Domain production when sufficient. For additional policy discovered during Application GREEN/BLUE, open the next focused Domain RED cycle before implementing it.

Example: `T-1 CreateChannel Application RED + outgoing-port doubles` -> `T-2 Channel/ChannelName/ChannelPolicy/AccessGrant Domain RED/GREEN/BLUE + LAYER-GATE-DOMAIN` -> `resume T-1 Application GREEN/BLUE + LAYER-GATE-APPLICATION`. Split each Domain invariant into its own micro-cycle; do not prebuild every object named in the spec.

## Layer Scope And Exceptions

- Do not invent a domain change for an application-only behavior. Record `LAYER-GATE-DOMAIN: not_affected` and prove the existing domain suite remains green.
- For a genuinely Domain-only change with `application: not_affected`, start at Domain RED and record why no use-case behavior changes; do not invent an Application change. Whenever Application is affected, its RED starts first.
- Do not invent core behavior for a pure adapter or composition change. Characterize the existing core, record why it is unchanged, and begin new test code at the closest affected boundary.
- When every outer layer is `not_affected`, run the existing executable boundary as GREEN acceptance verification when one exists; record `Gate 3-BOUNDARY: not_affected` and do not manufacture a failing boundary test or outer production change.
- A layer may be skipped only with `status: not_affected`, an evidence-based reason, and its dependency precondition recorded at the selected risk-profile depth.
- Outer-layer tasks may be planned early but must depend on `LAYER-GATE-APPLICATION`. They may not create production handlers, adapters, clients, repositories, DI, or IaC while an affected inner gate is incomplete.
- Parallel work may occur within the same opened layer only when file ownership is independent. Do not parallelize outer production ahead of an incomplete inner gate.

## Unit Test Doubles

- Domain tests normally use real domain values and need no mocks.
- Application tests replace only outgoing ports with small hand-written stubs, fakes, spies, or mocks.
- Prefer state/result assertions. Verify calls only when the interaction is part of the observable contract, such as publishing an event or invoking an inventory transfer port.
- Test doubles contain configurable results and captured calls; they do not contain business rules or assertions.
- Do not add generated mocks or third-party mocking libraries/frameworks for new or changed tests; use small hand-written doubles. Third-party HTTP/API integration dependencies may use WireMock or a small hand-written HTTP stub. A language may keep its established test runner/assertion library; Go uses `testing` plus the approved `testify/assert` or `testify/require` assertion helpers.

## Required SDD Evidence

Each task declares:

- `development_layer: domain | application | boundary | infrastructure | interface | composition | verification | documentation`;
- `layer_gate` opened or required;
- `depends_on` for the start milestone (Application RED for demanded Domain work), plus a separate completion dependency when the open Application task must wait for `LAYER-GATE-DOMAIN`;
- test ID, RED/GREEN command, owned files, and done condition;
- `status: planned | red | green | passed | not_affected | blocked`.

The profile's `design.md` (or compact L1 design section) contains **Development Sequence And Layer Gates**. Tasks follow that sequence and route Gate 3 once per affected RED scope. Record layer results in the profile's existing evidence; use separate routing/verification files only when their conditional trigger applies.

When composition is affected, the plan also names the owning business module and its single DI entry point. C# records `Add<Module>Domain`, `Add<Module>Application`, `Add<Module>Infrastructure`, `Add<Module>Interface`, and `Add<Module>Module`; Go records the module `di` package, initializer/output, lifecycle cleanup, and executable-root aggregation.
