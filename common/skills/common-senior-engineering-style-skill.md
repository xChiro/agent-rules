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

- Use SDD for behavior changes: User Stories, abstract BDD acceptance, explicit domain model/business policy, Application-first RED, demanded Domain RED-GREEN-BLUE, Application GREEN-BLUE, conditional executable boundary RED, outer-layer GREEN/BLUE, gates, and convergence.
- Identify the stable canonical capability and create the L1–L3 active change before production code. Keep canonical paths under `specs/capabilities/`, change evidence under `specs/changes/`, and lifecycle state out of folder names.
- Assign and preserve stable IDs for every SDD element. Pair every definition with a concise human-readable title using `<ID> — <title>` for display and separate `*_id`/`*_title` fields in structured data; keep the title consistent across artifacts.
- Maintain the selected risk profile: one compact L1 file, four L2 files, or governed L3 evidence.
- Create `parallel-tracks.md` only for actual concurrent work; sequential work records no parallel artifact.
- Show the complete SDD plan, including tests and implementation scope, and obtain one human approval before spec writes or RED; check actual RED evidence through scoped technical Gate 3 before each affected layer GREEN.
- Use ATDD first: actor, acceptance outcome, observable behavior.
- Write BDD Given/When/Then scenarios for meaningful User Stories.
- Use TDD after acceptance framing: start with an Application use-case RED and hand-written outgoing-port doubles, derive required Domain RED/GREEN/BLUE, then complete Application GREEN/BLUE; create executable public-boundary RED only after the core gate and only when outer production is affected.
- Keep every test layer execution-independent: Domain, Application, and Boundary each have a standalone clean-state command, own their state/setup/cleanup, and never require another test layer to run first.
- Never edit production code for behavior until the relevant unit/domain/application/component test exists, maps to a `TEST-*` ID, and fails for the intended reason.
- Keep TDD as a working method, not a file naming convention.
- Treat BLUE as mandatory, not polish: refactor mapped production and test code while green; verify business names, duplication, value-object ownership, Clean Code, SOLID, Clean Architecture, CQRS, test isolation, and `< 150` physical lines before closing the cycle.
- Read the existing code before designing; copy the local shape unless it is clearly broken.
- State the actor, business outcome, boundary touched, and risk before changing behavior.
- Work in small inside-out slices: spec/BDD, Application RED, required Domain test/code, Application GREEN/BLUE, boundary test, infrastructure, delivery interface, composition, verification, convergence.
- Split tasks by one scenario, one business rule, one boundary, one adapter, or one protected refactor.
- Execute one human-titled `T-* — <action and outcome>` microtask at a time and update task status/evidence before starting another. At 60% context usage, checkpoint the active change and request a new context for the next AI.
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
- Do not start new outer production code until `LAYER-GATE-APPLICATION` passes; implement infrastructure, delivery interfaces, and composition/IaC in that order.
- Reject generic, entity-wide, multi-query, and renamed repositories. Do not extend a legacy broad interface; split each touched behavior into its focused port and adapter within the approved change scope.
- Prefer composition over inheritance-style embedding.
- Treat concurrency, caching, generics, reflection, background work, and worker pools as design decisions that require evidence.
- Avoid "just in case" code, flags, optional paths, and unused methods.
- Treat duplicated business rules, validation, mapping, permissions, and error decisions as defects.
- Do not treat superficial text similarity as a reason to create a generic abstraction.

## Review Checklist

- Did one plan approval cover spec writes and RED, and did each scoped technical Gate 3 pass before that layer's GREEN?
- Does every task explicitly define sequential/parallel execution, track ownership, dependencies, and execution wave?
- Does every defined SDD ID have a specific human-readable title that stays consistent wherever that ID appears?
- Were User Stories and Given/When/Then acceptance scenarios written or updated before production code?
- Were traceable unit-level tests written and confirmed RED before production code?
- Did every GREEN complete a recorded BLUE refactor for production and tests, with post-BLUE commands green and every changed maintained source/test file below 150 physical lines?
- Did domain/application pass before executable boundary and outer-layer production work, with every layer gate recorded?
- Did each affected test layer pass alone with `depends_on_test_layer: none`, deterministic cleanup, and no cross-layer mutable state?
- Was user/product verification requested when intent was ambiguous or risky?
- Are the risk-profile artifacts and any conditionally triggered routing/parallel/governance evidence converged with the code?
- Did final review approve the canonical merge, and did consolidation update the stable capability plus archive the change with no active duplicate?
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
