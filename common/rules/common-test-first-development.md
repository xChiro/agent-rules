---
rule_id: RULE-COMMON_TEST_FIRST_DEVELOPMENT
trigger: model_decision
description: "Mandatory RED-GREEN-BLUE protocol: classify the test, prove RED, implement only mapped behavior, then complete a verified behavior-preserving BLUE refactor."
---

# Common Test-First Development

Apply this rule to every workflow that creates or changes production behavior. BDD and an approved spec describe the intended outcome; they do not replace an executable test. Manual QA, a build, typecheck, lint, coverage, or a test written after implementation cannot authorize production code.

## Non-Negotiable Production Lock

Before editing a production file for a behavior partition, the agent must have:

1. one recorded behavior partition and stable `TEST-*` ID;
2. the appropriate `test_type` and, when applicable, `test_layer` and `integration_scope`;
3. the exact standalone test command and expected failure reason;
4. executable test code that was run and is RED for the intended missing behavior;
5. evidence that mapped production files are unchanged for the current cycle; and
6. the scoped Gate 3 technical result required by the owning lifecycle.

A passed technical RED check unlocks only the production files and behavior mapped to that cycle. If GREEN requires an unplanned production responsibility, stop, keep production unchanged, add a new test-first cycle, and pass the applicable technical RED check. Do not pre-create production types, interfaces, DTOs, schemas, services, handlers, adapters, components, hooks, configuration, or wiring “for the next test.”

A test may initially fail to compile only when the missing production symbol is the intended behavior boundary, the failure is narrow and recorded, and the rest of the test is valid. Toolchain, syntax, fixture, environment, or unrelated compilation failures are invalid RED.

Test harness changes may precede RED only when they are the minimum required to execute the test and contain no production behavior. Record them as `test_harness`, list their files, and prove production files stayed unchanged.

## Select The Test Before Writing It

Choose the lowest test level that can prove the behavior at its owning boundary:

| Production responsibility | Required primary test |
| --- | --- |
| Domain invariant, value object, entity transition, or pure business policy | `test_type: unit`, `test_layer: domain` |
| Application command, query, orchestration, or outgoing-port policy | `test_type: unit`, `test_layer: application` |
| Pure frontend function, reducer, parser, validator, mapper, or service policy | `test_type: unit`, `test_layer: application` |
| Component, hook, page, route, accessibility state, or user interaction | `test_type: component`, `test_layer: boundary` |
| REST, message, worker, CLI, or other real public entry plus delivery/composition | `test_type: integration`, `test_layer: boundary`, `integration_scope: http` or the equivalent public-entry scope |
| Owned database, queue, cache, storage, cloud adapter, or migration behavior | `test_type: integration`, `test_layer: infrastructure`, `integration_scope: infrastructure`; enter through the Application use case and use the real local resource |
| Third-party HTTP/API client translation, timeout, or failure mapping | `test_type: integration`, `test_layer: infrastructure`, `integration_scope: infrastructure`; use WireMock or an approved controlled simulator |
| Checked-in CI, IaC, schema, or configuration behavior | `test_type: contract`, `test_layer: composition`; run the repository's executable policy/schema/template validator |
| Critical cross-system user journey selected by risk | `test_type: e2e`, `test_layer: boundary`; supplemental to, never a replacement for, the owning unit/component/integration RED |

Backend runtime tests still use only the canonical `unit` and `integration` suites. `contract` is an executable artifact/policy check and `e2e` is a risk gate, not a third backend runtime suite.

Do not choose a unit test for framework wiring, persistence, serialization, routing, or infrastructure just because it is faster. Do not choose integration/E2E when a domain or application unit test owns the rule. A public-boundary scenario may supplement inner tests but cannot replace them.

## RED → GREEN → BLUE (Refactor) Micro-Cycle

Execute one behavior partition at a time. For backend slices, apply `RULE-COMMON_INSIDE_OUT_DEVELOPMENT`: Application RED starts first; a required Domain responsibility opens its own nested RED/GREEN/BLUE before Application completion. Record the pending Application task and resume it after the Domain gate, with each scope retaining its own Gate 3 and evidence:

1. **Classify** — record `test_type`, layer/scope, test path, standalone command, expected failure, mapped production files, and why this is the lowest correct level.
2. **RED** — write only the test and minimum behavior-free harness, run it independently from clean state, and confirm the actual failure matches the expected missing behavior.
3. **Review** — invoke `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW`; production remains locked until its scoped technical check passes.
4. **GREEN** — write the smallest mapped production change that makes the current test pass. Do not add behavior for later scenarios.
5. **Verify GREEN** — run the focused test, then the affected standalone layer/scope command. Both must pass.
6. **BLUE (Refactor)** — refactor the mapped production code and its tests while behavior remains green. Remove duplication, dead code, primitive obsession, mixed responsibilities, and boundary leaks; improve business names and cohesion; keep every in-scope maintained source, test, configuration, CI, and script file below 150 physical lines.
7. **Verify BLUE** — after each small refactor run the narrowest relevant test, then rerun the affected layer/scope command. Confirm Clean Architecture dependency direction, actor-based SRP, CQRS ownership, test-layer isolation, and the file-size inventory before the layer gate passes.
8. **Record** — complete RED, GREEN, and BLUE evidence in the selected profile's `change.md`, `tasks.md`, or L3 `verification.md` before starting the next partition.

BLUE is mandatory whenever GREEN adds or changes maintained production or test code; “the test passes” is not the end of a TDD cycle. BLUE must review both sides of the behavior:

- **Production code**: keep Domain policy and invariants inward, Application orchestration and consumer-owned ports focused, Infrastructure/Interface translation thin, and Composition last. Extract a value object when a primitive represents a domain concept with validation, normalization, equality, units, range, or other invariants; do not wrap primitives ceremonially when no domain rule exists.
- **Test code**: keep one observable behavior per test, exact Arrange/Act/Assert ownership, fresh Mothers/builders, small SUT factories, hand-written outgoing-port doubles, deterministic isolation, and no business policy or assertions hidden in helpers.
- **All maintained files**: count physical lines after refactoring. Exactly 150 lines fails the canonical `< 150` limit. Split only along a real actor, responsibility, behavior, fixture, data builder, adapter, or boundary.
- **Stop condition**: if BLUE discovers or requires new observable behavior, a new production responsibility, a public-contract change, or a new invariant, stop refactoring and open the next approved RED cycle.

Never batch several RED tests and then implement them as one large GREEN unless the approved spec proves they are one indivisible behavior partition. Prefer one failing example and one minimal production response at a time.

## Existing Behavior And Refactors

A behavior-preserving refactor does not manufacture a failing test. It requires existing GREEN protection or a new characterization test that passes against the current behavior, followed by Gate 3 evidence before production structure changes. If the task changes observable behavior, it is not a refactor and must return to a normal RED cycle.

A production defect starts with a regression test at the lowest owning layer. Add public-boundary regression evidence when the defect is observable there or the root cause is outer wiring. Never fix first and add the regression test afterward.

## Required Evidence

For every production file changed, the selected risk profile must identify:

- `behavior_partition_id`;
- `test_id`, `test_type`, `test_layer`, and optional `integration_scope`;
- test file and standalone command;
- expected and actual RED reason;
- scoped Gate 3 technical result;
- mapped production files;
- focused and layer/scope GREEN commands;
- BLUE production/test refactor summary;
- BLUE value-object decision (`introduced | reused | not_applicable`) and reason;
- BLUE Clean Architecture/SOLID/CQRS review;
- physical-line inventory for every in-scope maintained source and test file;
- focused and affected-scope commands/results after BLUE; and
- `manual_qa: supplemental | not_applicable`, never `primary`.

Final validation fails when a changed production file has no mapping to an approved RED/GREEN/BLUE cycle, when BLUE omits production or test cleanup, when an in-scope maintained file is `>= 150` physical lines without an authorized exception, when the selected test level does not own the behavior, or when repository history/evidence shows production preceded its test.

L1 stores this mapping compactly in `change.md`; L2 stores it in `tasks.md`; L3 may split it between `tasks.md`, `traceability.yaml`, and `verification.md`. Evidence depth changes, test-first rigor does not.
