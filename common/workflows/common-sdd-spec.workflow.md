---
workflow_id: WORKFLOW-COMMON_SDD_SPEC_WORKFLOW
trigger: manual
description: "Discover canonical capability ownership and create a risk-scaled active change delta before implementation."
---

# Common SDD Spec Workflow

Use this workflow when product behavior, a public contract, business policy, executable structure, or governed risk needs an SDD change. For reported defects, classify and reproduce through `WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW` first. L0 documentation and agent-configuration work does not create an SDD change folder.

## Phase 0: Discover Canonical Ownership Read-Only

Before writing under `specs/`:

1. Read `specs/index.md` and the relevant `specs/capabilities/*/spec.md` files.
2. Search active and archived changes only for ownership evidence or prior rationale; do not load every archive entry by default.
3. Identify the business capability that owns the current and requested behavior.
4. Classify the risk L0–L3 using `RULE-COMMON_CHANGE_RISK_CLASSIFICATION`.
5. Record two independent actions:

```yaml
canonical_action: create | modify | not_affected
change_action: create_delta | compact_change | none
canonical_path: specs/capabilities/<capability>/spec.md | not_applicable
change_path: specs/changes/active/<change-id>/ | not_applicable
```

Use `modify + create_delta` for an L2/L3 evolution of an existing canonical spec, including one whose current behavior was previously verified. Use `modify + compact_change` for an L1 local behavior change. There is no `new-linked-spec` action.

Create a new capability only when business ownership, vocabulary, lifecycle, or contract is independently meaningful. A new endpoint, screen, ticket, bug, or implementation layer is not by itself a new capability.

## Phase 1: Single Plan And Test Approval

Present:

- risk and artifact profile;
- canonical owner and the exact current requirements affected;
- canonical/change actions and stable paths;
- summarized ADDED/MODIFIED/REMOVED behavior;
- design, tests-before-production, gates, documentation, risk, and rollback impact;
- BDD examples, test types and scopes, standalone commands, expected RED reasons, mapped production files, and the RED/GREEN/BLUE sequence;
- required conditional artifacts and the concrete trigger for each;
- any new capability or split, with its independent business ownership justification.

Ask explicitly:

```text
¿Apruebas este plan completo, sus specs activas, pruebas y alcance de implementación? Ejecutaré RED/GREEN/BLUE y los checks técnicos previstos sin pedir aprobación por cada paso; presentaré el resultado final para tu revisión antes de consolidar.
```

Approval authorizes the named active artifacts, test plan, mapped production scope and verification. It does not authorize early mutation of the canonical spec: the canonical merge occurs after final verification through `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`. Material changes to behavior, scope, risk, trust boundary or test strategy require a revised plan and renewed plan approval.

## Phase 2: Create The Risk-Scaled Change

After approval, create only the profile selected by `RULE-COMMON_SDD_SPEC_STRUCTURE`:

- L1: `change.md`;
- L2: `change.md`, `delta.md`, `design.md`, `tasks.md`;
- L3: L2 plus `traceability.yaml`, `verification.md`, `security-review.md`, and `rollout.md`.

Add optional artifacts only when their stated trigger applies. In particular:

- create `parallel-tracks.md` only for real concurrent execution;
- create `workflow-routing.md` only for ambiguous or multi-workflow routing;
- create `handoffs/` only for actual ownership transfer or L3 independent review;
- prepare a final AI snapshot only when `context_scope` is `existing` or justified `initialize`.

For a new capability, prepare its initial canonical content as part of the delta; do not publish it under `specs/capabilities/` until consolidation.

## Phase 3: Define Intent And Test-First Work

Invoke `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` for every behavior change. Use its business-value, examples, ubiquitous-language, and Given/When/Then contract as the source of acceptance meaning before selecting executable test details.

For every behavior partition:

1. define the observable requirement and acceptance scenario in the compact delta or `delta.md`;
2. record domain/business-policy impact before technical design;
3. select the lowest correct test type, layer/scope, `TEST-*`, path, standalone command, and expected RED reason;
4. map the test to the production files it may unlock after the scoped technical RED check;
5. order backend work Application RED -> demanded Domain RED/GREEN/BLUE/gate -> Application GREEN/BLUE/core gate -> Boundary -> Infrastructure -> Interface -> Composition when affected; distinguish Application start from completion dependencies and never schedule Domain before an affected Application RED;
6. record documentation, quality, security, coverage, rollout, and rollback work required by risk.

Traceability depth is profile-specific:

- L1 maps requirement/criterion -> test in `change.md`;
- L2 maps requirement -> task -> test -> production files in `tasks.md`;
- L3 maintains exhaustive `traceability.yaml`.

If discovery materially changes approved intent, scope, risk, trust boundary, or test strategy, pause, show evidence and the revised plan, obtain renewed plan approval, and update only affected artifacts. Git plus the archived change preserve history; do not create a per-adjustment history file unless regulation explicitly requires it.

## Phase 4: Implement The Approved Plan

Record the final active artifacts, unresolved questions, first RED, affected layer gates, and routing. The single plan approval already authorizes the planned tests and implementation; do not ask again to start RED. Each behavior partition still requires actual RED evidence and a passed scoped technical Gate 3 before its mapped production changes.

Use inline `primary_workflow` and `supporting_workflows` by default. When multiple workflows or phase ownership would be ambiguous, create/update `workflow-routing.md` and explain why it is necessary.

Select exactly one implementation primary by canonical ID from the actual project/runtime:

- Go backend: `WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW`;
- C# backend: `WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW`;
- React frontend: `WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW`;
- non-React web frontend: `WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW`.
- another runtime without a matching primary: `WORKFLOW-COMMON_SDD_IMPLEMENT_CHANGE_WORKFLOW` with the repository's actual test and architecture conventions.

Record applicable REST, Lambda, SNS, SQS, React API-client, CI pipeline, migration, or refactor workflows as `supporting_workflows`; never replace the common lifecycle with a boundary workflow. After writing the active change, continue under `WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW` and execute the selected implementation primary for each mapped task.

## Phase 5: Converge, Verify, Consolidate

After implementation:

1. converge the risk-profile artifacts with code, tests, contracts, documentation, and actual gate results;
2. invoke `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW` for final evidence review;
3. after approval, invoke `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW` to merge the delta, update `specs/index.md`, and archive the change;
4. run `WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW` only when its conditional context trigger applies.

## Non-Negotiable Rules

- Discovery is read-only.
- L0 work creates no ceremonial SDD change folder.
- One active change may affect multiple canonical capabilities, but each affected capability and delta is explicit.
- A verified canonical spec may evolve through an approved delta; its previous state remains recoverable from Git and the archive.
- Canonical paths never include lifecycle status.
- No implementation starts before the single plan approval, profile artifacts, and the applicable RED/passed scoped technical check.
- No change is complete while an active copy remains after successful archival.
