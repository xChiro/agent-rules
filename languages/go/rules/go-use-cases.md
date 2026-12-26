---
rule_id: RULE-GO_USE_CASES
trigger: model_decision
description: "Go use case rules for Clean Architecture and CQRS"
globs: "**/*.go"
---

# Go Use Cases

This rule owns Go Application orchestration. Use `RULE-GO_CLEAN_ARCHITECTURE`
for ports, DTO mapping and composition; `RULE-COMMON_INSIDE_OUT_DEVELOPMENT`
for Application RED first, derived Domain cycles and outer-layer gates.

## Naming And Scope

Name an owning use case with a business agent noun: `PartyCreator`,
`MemberEnroller`, `OrderCanceller`; match the `snake_case.go` filename.
Avoid `UseCase`, `Service`, `Handler` and verb-only orchestrator names unless an
established repository exception applies. CQRS requests/ports retain their own names.
Identify actor, single responsibility, current acceptance and required boundaries.
Create only currently consumed contracts; no speculative ports or unused doubles.

## RED Before Implementation

Write the Application scenario under `tests/unit/{capability}/application/{use_case}/`.
Use `Test_given_condition_when_action_then_expected`, one business-significant
scenario per test; compact table-driven validation rows may follow the same rule.
Test important accepted/rejected partitions and denied side effects, not private
method calls. Required contracts and outgoing-port doubles may initially yield a
narrow intended compile RED; record it before Gate 3-APPLICATION.

Go's standard `testing` runner, Testify assert/require and hand-written doubles are
required. Follow `RULE-GO_TEST_ASSERTIONS`, `RULE-COMMON_TEST_ASSERTION_STRUCTURE`
and `RULE-COMMON_TEST_DATA_AND_DOUBLE_PATTERNS`: exact Arrange/Act/Assert sections,
one executable Act statement on one physical line, assertions only in Assert.
Use `require.NoError` before dependent checks; `assert.NoError` only if continuation
is safe. Helpers/doubles return values, errors or captured calls; no hidden assertions.
Use fresh builders/mothers, a focused SUT factory and deterministic clocks/IDs.
Domain values stay real; substitute only outgoing Application ports, never the SUT.

## GREEN And BLUE

After scoped RED approval, derive required Domain work, complete its gate and
resume the Application. A use case orchestrates pure Domain behavior through
consumer-owned command/query/validation ports; one `Execute` behavior per port,
one Infrastructure adapter per behavior, never a god repository.

Constructor `NewMemberEnroller(...)` accepts required dependencies explicitly.
Request/response types each own a file and contain no external schema tags.
Application decides sequencing and failure outcomes; Domain owns invariants.
Do not mix transport mapping, provider calls or module wiring into the use case.
Use concrete collaborators internally when no real substitution boundary exists.

For I/O, `context.Context` is the first argument; never store it in the struct.
Return error last, wrap technical failures with `%w`, branch with `errors.Is/As`,
never error strings. Do not log and return unless this is the final process boundary.

With tests green, perform mandatory BLUE: actor-based SRP, SOLID, Clean Architecture,
CQRS, value-object decision, duplication and names. Keep files strictly `< 150`
physical lines; target functions of 20 lines when practical without artificial
micro-splitting. Remove unused code and rerun the narrow scenario plus affected
regressions. Record evidence once in the change artifact.

## Verification

Apply `RULE-COMMON_TESTING_STRATEGY` for Domain unit coverage and the risk-based
integration/E2E process plan. Application tests prove orchestration, error propagation
and side effects. Real resource wiring and public boundaries belong to the existing
integration scopes, after core gates; critical journeys follow the E2E risk gate.
