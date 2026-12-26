---
rule_id: RULE-GO_CLEAN_CODE
trigger: model_decision
description: "Go clean code rules for Clean Architecture projects"
globs: "**/*.go"
---

# Go Clean Code

This rule owns Go readability and idioms. `RULE-GO_CLEAN_ARCHITECTURE` owns layer,
CQRS, DTO and DI constraints; `RULE-GO_USE_CASES` owns Application specialization.
Apply `RULE-GO_SOLID_DESIGN` and `RULE-GO_ADVANCED_PRACTICES` when their decisions
are involved. Common lifecycle/test rules retain gates and execution order.

## Cohesion And Size

Every actor-visible backend behavior has an owning Application use case. Review
all five SOLID principles: actor-based SRP, OCP, LSP, ISP and DIP. Record current
actors/change reasons and relevant contract/ownership evidence; SRP is not an
arbitrary method count. Keep inward dependencies and narrow responsibilities.

Every in-scope maintained file stays strictly `< 150` physical lines. Target
functions of 20 lines when practical; split at business, repeated semantic, test
or layer boundaries, not merely because a method has multiple statements.
One named CQRS struct/interface and one DTO per file; entities, value objects and
exported architectural types each own a matching file. A small private helper type
may stay with its sole consumer if splitting reduces clarity.

Keep each method cohesive. Do not mix validation/persistence, authorization/mapping
or business decisions/transport responses. Use simple guards (`if err != nil`)
and local validation. Refactor repeated/growing type/status variation with the
common conditional-refactoring matrix: decompose, consolidate predicates, guards,
special case or current strategy/state/polymorphism. Do not replace clear checks
with speculative patterns. Refactor only while tests are green.

## Names And Structure

Use short lowercase business packages, `snake_case.go` and `snake_case_test.go`.
Exported names use PascalCase; private functions/variables use camelCase. Keep
ubiquitous abbreviations consistent (`ID`, `URL`). Names express current purpose.
Business folders and types should reveal the capability, not generic technical bags.
Keep value objects in `value_objects/`, entity errors grouped by business concept.
File order: package docs, grouped imports, constants, type, variables, functions.
Use `go fmt`; comments explain intent, exported contracts and surprising decisions,
not obvious syntax. Remove unused imports, variables, types and functions.

## Go Idioms

- Pass only required parameters; group a cohesive request when many values travel
  together, rather than imposing ceremony on a simple function.
- Put context first for I/O/request work; never store it in structs or pure Domain.
- Return errors last; handle immediately, wrap with `%w`, use `errors.Is/As`, never
  error-string decisions. Prefer sentinels for simple business conditions and typed
  errors only for current structured data needs. Messages start lowercase.
- Panic only for unrecoverable programmer errors or deliberate test `must` helpers,
  never ordinary business failures. Recovery belongs at process boundaries.
- Keep entity state private; methods preserve invariants. Value objects are immutable
  and validate construction; do not expose mutable collections, return copies.
- Define small interfaces by real consumers. Prefer explicit composition; embed only
  to intentionally expose behavior. No generic repositories/use cases.
- Every goroutine has an owner, cancellation and error handling; use errgroup for
  grouped parallel I/O when failure should cancel siblings. Bound concurrency.
- Profile/benchmark before optimization except obvious algorithmic improvements.
  Log once at the final boundary, preserve error identity and never expose secrets.

## Duplication And YAGNI

Give each business decision, validation, permission and error mapping one owner.
DTOs own their mapping; reusable setup belongs to a focused fixture/builder/provider.
Extract when changes must track together, a domain concept repeats, repetition is
established or extraction protects a boundary and simplifies callers. Prefer named
functions/value objects before reflection, generics or framework abstractions.

Similar syntax across different meanings/layers or local scenario data is not
sufficient evidence. Keep small explicit code when clearer; do not invent an
abstraction merely because two blocks look alike. Delete unused code and speculative
extension points; apply security and current public contracts deliberately.

## Tests And Checks

Use Go `testing`, Testify assert/require and hand-written outgoing-port doubles,
never generated mocks or mocking frameworks. Apply `RULE-GO_TEST_ASSERTIONS` and
common assertion/isolation/data rules. One concept per test; business-significant
scenarios have Given/When/Then names. Unit tests prove behavior and denied side
effects, not getters/constants/private structure. Use real Domain values.

Apply `RULE-COMMON_TESTING_STRATEGY` for Domain unit coverage and process evidence.
Run applicable native `go fmt`, `go vet`, configured lint, affected tests and race
checks; preserve reproducible results. Quality is measured by protected behavior,
clear ownership and passing applicable gates, not extra tests for a project number.
