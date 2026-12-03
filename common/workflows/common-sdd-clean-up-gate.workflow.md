---
workflow_id: WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW
trigger: manual
description: "Risk-scaled final code-quality review and controlled behavior-preserving cleanup."
---

# Common SDD Clean Up Gate Workflow

Run after each behavior partition has completed BLUE and before final risk-selected security/coverage review. This gate verifies BLUE across the complete diff; it does not postpone refactoring until the end. Review every changed maintained source, test, configuration, CI, and script file; generated/vendor/binary exclusions require evidence.

## Evidence Location

- L1: record review, findings, actions, commands, and decision in `change.md`.
- L2: record them in `tasks.md` or a concise section of `change.md`.
- L3: create/use `code-quality-review.md` when governed or when findings are too complex for `verification.md`.

Do not create routing, traceability, history, or review files merely to state `not_affected`.

## Review Scope

Inspect the complete diff and adjacent owners. Record final file list, physical line counts, responsibility/actor, naming, dependency direction, tests, value-object decisions, and exclusions. Every in-scope maintained file must remain below 150 physical lines unless an authorized exception has owner, reason, and expiry.

Run repository-native formatter, compiler/typecheck, linter, unused/dependency checks, architecture/cycle checks, complexity/CRAP, duplication, and relevant test scopes where available. Where tooling is absent, record a deterministic manual search and its exact scope.

Manually verify:

- actor-based SRP plus OCP, LSP, ISP, and DIP;
- Application-first RED -> demanded Domain cycles -> Application completion -> outer development, with inward compile-time dependencies Application -> Domain;
- provider-neutral Domain/Application names;
- one focused command/query port and adapter per behavior;
- thin handlers/controllers/composition;
- one owner for business rules, authorization, validation, mapping, and errors;
- value objects own meaningful domain validation/normalization/invariants instead of repeated primitive checks, without ceremonial wrappers;
- test code follows the same actor/responsibility, `< 150` line, naming, duplication, architecture, and isolation discipline as production;
- no meaningful duplication, speculative abstraction, dead branch, hidden side effect, or unjustified conditional complexity.

## Findings And Cleanup

Give actionable findings stable `QUALITY-FINDING-*` IDs when independent reference helps. A finding records severity, category, file/evidence, action, owner/task, protection test, and verification command.

No blocker/high or unapproved medium finding may remain. For behavior-preserving fixes:

1. add a small refactor task to the existing profile artifact;
2. confirm GREEN protection or add a characterization test;
3. confirm the refactor is covered by the existing plan approval and pass the scoped technical Gate 3 check;
4. invoke `WORKFLOW-COMMON_SDD_REFACTOR_LIFECYCLE_WORKFLOW` and the category workflow actually needed;
5. make one named Fowler transformation or ownership correction at a time;
6. rerun the narrowest tests, then the complete review.

Route findings to their actual owner: `WORKFLOW-COMMON_SDD_REFACTOR_PRODUCTION_CODE_WORKFLOW`, `WORKFLOW-COMMON_SDD_REFACTOR_UNIT_TESTS_WORKFLOW`, `WORKFLOW-COMMON_SDD_REFACTOR_INTEGRATION_TESTS_WORKFLOW`, or `WORKFLOW-COMMON_SDD_REFACTOR_HTTP_TESTS_WORKFLOW`. Recording these supporting workflows inline is sufficient unless routing is ambiguous.

Reject repository-shaped grouping: generic/entity-wide CRUD ports, multi-query interfaces, renamed repositories, and infrastructure adapters that collect unrelated operations must be split by owned command/query behavior.

If the proposed cleanup changes observable behavior, contract, security, data semantics, migration, event meaning, or CQRS responsibility, stop and return to the normal delta lifecycle.

## Human Review

Record final scope, commands/results, refactors, protected behavior, remaining approved exceptions, and confirmation that no behavior changed. Include this evidence in the single final human review; no separate cleanup approval is needed.

## Done

- Every behavior-changing partition has reproducible RED, minimum GREEN, and mandatory BLUE evidence.
- Every changed maintained file was reviewed or explicitly excluded.
- File size, naming, Clean Code, SOLID, Clean Architecture, CQRS, complexity, duplication, dead code, and tests pass or have authorized exceptions.
- Required cleanup followed behavior-preserving test evidence and gates.
- The result is stored at the selected risk depth without universal artifacts.
- This gate reviews code quality only; it does not stop processes, remove worktrees, or delete branches. Post-merge workspace housekeeping follows the delivery policy separately.
