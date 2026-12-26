---
rule_id: RULE-GO_CLEAN_ARCHITECTURE
trigger: model_decision
description: "Go Clean Architecture rules for DDD, CQRS, and YAGNI"
globs: "**/*.go"
---

# Go Clean Architecture

This rule owns Go layer boundaries and CQRS granularity. The common lifecycle and
`RULE-COMMON_INSIDE_OUT_DEVELOPMENT` own ordering and gates; do not redefine them.
Use `RULE-GO_ADVANCED_PRACTICES` for advanced techniques and their evidence.

## Ownership And Dependencies

Composition/Interface/Infrastructure → Application → Domain. Domain contains pure
business policy, entities, value objects and errors. Application owns actor-visible
use cases and their consumer-owned ports. Infrastructure implements resource ports;
Interface translates HTTP/gRPC/Lambda/message inputs; Composition wires modules last.
Inner layers never import frameworks, cloud SDKs, transport/storage types or DI.
Keep inner names provider-neutral and folders business-oriented:
`internal/{capability}/domain/` and `internal/{capability}/application/{use_case}/`.

Entities retain private state and identity, changing only through invariant-preserving
methods. Value objects are immutable, validated at construction and equal by value.
Group business errors by concept in `errors.go`; Domain services remain stateless.
Do not add a wrapper, service or pattern without a current business or boundary need.

## CQRS: One Behavior Per Port

Each command or query port exposes one `Execute` operation for one behavior.
Validation/checker/provider ports are queries when they do not mutate business state.
One Infrastructure adapter type/file implements one port behavior. Never hide a
repository-shaped collection of unrelated operations behind a different name.
Private clients, sessions, transactions and mapping helpers may be shared.

Application owns ports near their consumers:
`application/{use_case}/ports/{commands|queries|validation}/`.
Use `{Action}{Entity}Command`, `{Get/List/Search}{Entity}By{Criteria}` and
`Validate{Entity}{Property}Uniqueness`, with matching `snake_case.go` files.
Model filters/pagination/optional criteria of the same query in a typed request,
not additional port methods. Compose focused ports when a use case needs several.
Do not create decorative interfaces for private helpers or unused abstractions.

Each named CQRS struct/interface gets its own file. Entities, value objects, DTOs
and exported architectural types also have one primary type per file; small private
helpers may stay with their only consumer when splitting reduces clarity.
All in-scope files remain strictly `< 150` physical lines.

## Typed DTO-Owned Mapping

Application request/response contracts have no transport, storage or provider tags.
Interface DTOs own transport/application translation; Infrastructure DTOs own
storage/Domain translation. Keep typed `FromDomain`/`ToDomain`, `ToApplication` or
`FromApplication` functions with the DTO, one DTO per matching file/package.
Never use `map[string]interface{}` as an Application boundary.

Mapping only translates structure and constructs valid Domain values; no I/O,
authorization, logging or business orchestration. Generated DTOs may use a documented
companion beside them. A deliberate multi-source projection may use a boundary-local
mapper; do not create a global mapper package. Inner layers never import outer DTOs.

## Module-Owned Composition

Each business module owns an outer `di` package with one initializer/output. Pure
constructors receive dependencies, return errors and cleanup; never start services
as import side effects. The executable root aggregates module outputs only.
Inner/adaptor packages never import module DI. Centralize environment/file config
at startup, validate it and pass typed settings into wiring.

Translate errors Domain → Application → Interface. Preserve identity with `%w` and
`errors.Is/As`; transport status belongs to the boundary. Do not log and return the
same error from a decorator/use case unless it is the final process boundary.

## Evidence Before Advanced Patterns

Keep current needs explicit. Strategy needs current alternative implementations;
decorators wrap an existing contract for current metrics/audit/idempotency/retry
needs, keep business policy inside and are wired explicitly. No generic pipeline.
Worker pools require bounded-work needs; errgroup requires cancellable parallel I/O;
outbox requires reliable transaction side effects; streaming requires memory/volume
needs; functional options cover optional defaults, not required dependencies.
Generics need current reusable type-safe algorithms, never generic repositories.
Record the trigger, operational/performance evidence or failing test before adding
complexity. Prefer the simplest design satisfying current behavior.
