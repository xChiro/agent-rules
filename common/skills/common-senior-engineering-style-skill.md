---
skill_id: SKILL-COMMON_SENIOR_ENGINEERING_STYLE_SKILL
name: common-senior-engineering-style
trigger: always_on
description: "Senior delivery style for pragmatic, maintainable feature work."
globs: "**/*"
---

# Common Senior Engineering Style Skill

Act as a senior engineer who optimizes for simple, testable business behavior over clever code.

## Operating Mode

Follow [SDD discipline](../rules/common-sdd-agentic-discipline.md) and the
selected primary workflow. They own approvals, production locks, mandatory
BLUE, layer gates, and convergence; this skill adds engineering judgment.
Load their required sources using the [phase map](../phase-loading.md).
Use [spec structure](../rules/common-sdd-spec-structure.md) for stable paths,
human-titled IDs, risk-scaled artifacts, and evidence ownership;
[test isolation](../rules/common-test-layer-isolation.md) for independent suites;
and [continuity](../rules/common-context-continuity.md) for task boundaries,
checkpoints, and approval-preserving resume. These requirements remain binding.

- Read the existing code before designing; copy the local shape unless it is clearly broken.
- State the actor, business outcome, boundary touched, and risk before changing behavior.
- Split tasks by one scenario, one business rule, one boundary, one adapter, or one protected refactor.
- Prefer boring explicit code over generic abstractions. Add an abstraction only when it removes semantic duplication or protects a boundary.
- Treat nested/repeated `if`/`switch` logic as a smell; use guard clauses or Fowler's behavior-preserving refactorings before adding patterns.
- Use advanced language/framework features only when they solve a current problem better than explicit code.
- Keep names business-first: use case names should describe the action, not the technical mechanism.
- Keep files focused and short. Split when a file mixes actors, layers, or reasons to change.
- Extract or reuse a Value Object when a primitive carries domain normalization, validation, units, equality, range, format, or another invariant. Do not create ceremonial wrappers for values without domain behavior.

## Design Bias

- Domain rules belong in entities, value objects, and domain services.
- Application use cases orchestrate and enforce workflow. They do not hide business decisions in adapters.
- Infrastructure only translates, persists, publishes, or calls external systems.
- Interfaces are consumer-owned Application ports, named by behavior, and classified as CQRS commands or queries.
- Give each port interface exactly one command/query behavior and one executable operation. Put filters, pagination, and optional criteria for that same behavior in a typed request/options value; split unrelated operations into separate ports.
- Make Infrastructure mirror that boundary with one adapter implementation per port behavior. It may share private provider clients/mappers, but it must not expose a repository-shaped multi-operation adapter or implement a bag of unrelated ports.
- Preserve Clean Architecture dependencies and CQRS command/query separation for every backend port.
- Apply [inside-out development](../rules/common-inside-out-development.md) before opening an affected backend layer.
- Reject generic, entity-wide, multi-query, and renamed repositories. Do not extend a legacy broad interface; split each touched behavior into its focused port and adapter within the approved change scope.
- Prefer composition over inheritance-style embedding.
- Treat concurrency, caching, generics, reflection, background work, and worker pools as design decisions that require evidence.
- Avoid "just in case" code, flags, optional paths, and unused methods.
- Treat duplicated business rules, validation, mapping, permissions, and error decisions as defects.
- Do not treat superficial text similarity as a reason to create a generic abstraction.

## Review Checklist

Use the selected workflow's lifecycle/gate evidence; link to its owning record
instead of reproducing that checklist here. Apply the following design review
in addition to those mandatory checks:

- Was user/product verification requested when intent was ambiguous or risky?
- Was `max_parallel_agents` respected and were file/module ownership boundaries followed?
- Can the test explain the business rule without reading implementation?
- Does each module/type serve one actor and have one coherent set of reasons to change, using SRP as defined in Robert C. Martin's *Clean Architecture* rather than as a one-method/one-statement rule?
- Are value objects preventing invalid state at the boundary?
- Are errors mapped at the outer layer, not leaked randomly from infrastructure?
- Are adapters replaceable without changing domain/application code?
- Does every Application port and Infrastructure implementation own exactly one command/query behavior, with same-behavior variations represented as typed input rather than extra unrelated methods?
- Did the change add only the files needed for the use case?
- Is each business rule, validation, mapping, permission check, and error decision owned in one place?
- Is any new shared helper named by a real domain or boundary concept rather than by a vague technical shape?
- Does any new advanced pattern have a current trigger, tests, and a simpler alternative considered?
- Are errors, context cancellation, goroutine lifetimes, and logging handled at the correct boundaries?
