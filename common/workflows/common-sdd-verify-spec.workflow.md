---
workflow_id: WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW
trigger: manual
description: "Review final risk-scaled change evidence before canonical consolidation and archival."
---

# Common SDD Verify Spec Workflow

Use this workflow after implementation, refactoring, testing, documentation, and risk-selected gates converge. It approves or rejects the active change; `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW` owns the later canonical merge and archive move.

## Preconditions By Risk

- L1: `change.md` contains intent, compact delta or `canonical_scope: not_affected`, acceptance, design/tasks, requirement-to-test mapping, commands/results, risks, rollback, and outcome.
- L2: `change.md`, `delta.md`, `design.md`, and `tasks.md` agree with code and tests.
- L3: L2 plus `traceability.yaml`, `verification.md`, `security-review.md`, and `rollout.md` agree; risk-selected mutation/E2E/contracts also exist when applicable.
- Conditional routing, parallel, handoff, checkpoint, and context artifacts exist only when their triggers applied.
- No in-scope task, blocker, finding, placeholder, or unapproved exception remains.

## Phase 1: Validate Evidence

1. Run `WORKFLOW-COMMON_SDD_VALIDATE_CHANGE_WORKFLOW` and repository-native checks.
2. Compare the final diff with the approved delta and design. Return to `WORKFLOW-COMMON_SDD_SPEC_WORKFLOW` when behavior, boundary, risk, or scope changed.
3. Validate test-first mapping at the profile depth:
   - L1 requirement/criterion -> test and command in `change.md`;
   - L2 requirement -> task -> test -> production files in `tasks.md`;
   - L3 exhaustive `traceability.yaml`.
4. Reject production-first ordering, wrong-level tests, environment/tooling RED, unmapped production files, and manual QA used as primary evidence.
5. Reject missing mandatory BLUE evidence for production and tests, an unrecorded Value Object decision, architecture drift, files not `< 150` physical lines, or behavior added during BLUE without a new approved RED.
6. Review the exact proposed canonical merge and `specs/index.md` update. The canonical spec must contain current durable behavior, not the change's task or gate transcript.
7. Classify final context as `existing`, `initialize`, or `none`. Snapshot/index work is not required for `none`.

## Phase 2: Human Verification Review

Show the user:

- change ID, risk profile, active path, and canonical target paths;
- ADDED/MODIFIED/REMOVED behavior and acceptance evidence;
- implementation, test-first mapping, commands/results, and layer gates;
- applicable quality, security, coverage, mutation, E2E, documentation, rollout, and residual risk;
- conditional artifacts created and why; conditional artifacts omitted and why;
- exact canonical merge, index update, archive path, and context action.

Ask explicitly:

```text
La evidencia del cambio coincide con la implementación. ¿Apruebas consolidar el delta en las specs canónicas indicadas y archivar este cambio?
```

Do not edit canonical specs or move the active folder before explicit approval.

## Phase 3: Record And Route

After approval:

- record `validation_status: passed`, reviewer, date, source revision/reviewed diff, commands, residual risk, canonical targets, and intended archive path in the profile's evidence artifact;
- ensure every in-scope task is done and every follow-up has separate ownership;
- invoke `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`;
- invoke the final context-snapshot workflow only when consolidation classifies context as `existing` or `initialize`.

If consolidation or conditional context validation fails, the change remains active with `validation_status: blocked`. Do not report it as archived or current canonical truth.

## Outcomes

- `approved_for_archive`: evidence passed; consolidation may run.
- `blocked`: required evidence or convergence is incomplete.
- `superseded`: another active change replaces this proposal before consolidation; link and archive it as a non-applied proposal without mutating canonical behavior.
- `abandoned`: intent was withdrawn; archive the non-applied decision with reason and do not merge its delta.

## Done

- Evidence was evaluated at the selected risk profile, not a universal artifact checklist.
- The canonical merge and archive target are explicit and approved.
- Successful completion is reported only after consolidation proves stable canonical paths, an updated index, exactly one archive copy, and no active copy.
