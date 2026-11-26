---
workflow_id: WORKFLOW-COMMON_SDD_REFACTOR_PRODUCTION_CODE_WORKFLOW
trigger: manual
description: "Refactor backend production code while preserving behavior, Clean Architecture, named use cases, CQRS, and all SOLID principles."
---

# Common SDD Refactor Production Code Workflow

Use this tool for behavior-preserving BLUE refactors of production code in Domain, Application, Infrastructure, Interface, or Composition. Load `common-sdd-refactor-lifecycle.workflow.md` as the governing parent, apply the characterization/GREEN-protection exception in `RULE-COMMON_TEST_FIRST_DEVELOPMENT`, and use the language-specific refactor adapter when one exists.

This workflow may improve structure, ownership, duplication, complexity, naming, or boundaries. It must not change acceptance behavior, public contracts, authorization, security, data semantics, event meaning, or CQRS responsibilities. If any of those must change, stop and route through `common-sdd-spec.workflow.md`.

## Mandatory Design Contract

- Identify the affected actor and apply SRP exactly as Robert C. Martin defines it in *Clean Architecture*: **a module should be responsible to one, and only one, actor**. SRP is not one method or one statement per class.
- Preserve both Clean Architecture views: behavior-changing development starts Application RED → demanded Domain policy cycles → Application completion → outer adapters → Composition; behavior-preserving refactors use existing GREEN protection, while compile-time dependencies point inward as Composition/Interface/Infrastructure → Application → Domain.
- Keep every actor-visible backend behavior behind its named Application use case. Do not move business policy into controllers, handlers, adapters, repositories, DTOs, or composition.
- Keep Domain/Application names abstract and provider-neutral. Refactors must not create or retain names such as `DynamoDB`, `Cosmos`, `Kafka`, `SQS`, `SNS`, or `AWS` in inner-layer files, packages, ports, types, DTOs, events, methods, or errors; provider-specific names belong in outer adapters and composition only.
- Review all five SOLID principles before and after every structural wave: SRP, OCP, LSP, ISP, and DIP. Record actor, variation boundary, substitutability contract, interface consumer, and dependency direction.
- Preserve CQRS command/query separation, one executable operation and one behavior per focused port, error identity, cancellation, resource ownership, and public contracts. Split repository-shaped or multi-operation ports into one command/query interface per behavior and mirror the split with one Infrastructure adapter implementation per port; keep same-behavior variations in typed request/options values.
- Model concepts with identity-free domain semantics or invariants as Value Objects; reject wrappers that add no validation, behavior, or ubiquitous-language meaning.
- Keep each maintained production and test file `< 150` physical lines; exactly 150 fails. Split by actor, responsibility, or test concern without changing behavior.

## Execution

1. Show the refactor plan, scope, non-goals, affected actor/use case, files, tracks, and verification commands; obtain the parent lifecycle plan approval, or reuse it when this exact cleanup scope is already approved.
2. Update the selected risk-profile artifact and `TEST-*` protection evidence; add routing/traceability files only when their triggers apply. Proceed with test or mapped production edits within the existing plan approval; pass any required scoped technical check first.
3. Protect unchanged behavior with the smallest relevant unit or integration test. Apply exact `// Arrange`, `// Act`, and `// Assert`; `// Act` contains one physical-line call to the layer-appropriate SUT.
4. Pass technical Gate 3 for the protection evidence before production edits. Use `unit` for Domain/Application behavior and the applicable integration scope for outer behavior.
5. Make one behavior-preserving structural change at a time: rename, move responsibility, remove semantic duplication, extract a named concept, correct dependency direction, or apply one justified Fowler transformation.
6. Run the smallest affected test after each wave, then formatter, compiler/typecheck, linter, architecture, dependency, coverage, and quality gates required by the repository.
7. Re-run the complete clean-up analysis, including spaghetti/code smells, actor-based SRP, all SOLID principles, Clean Architecture, CQRS, and duplication.
8. Converge the selected risk-profile artifacts, conditionally applicable routing/traceability, and documentation.

## Done

- Behavior and public contracts are unchanged and protected by green evidence.
- The named use case, actor ownership, dependency direction, and all five SOLID checks are recorded and pass.
- No business policy moved outward and no speculative abstraction was introduced.
- The common clean-up gate and documentation gate pass.
- BLUE production/test evidence, the Value Object decision, and the `< 150` inventory are recorded.
