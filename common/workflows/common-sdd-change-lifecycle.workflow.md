---
workflow_id: WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW
trigger: manual
description: "End-to-end risk-scaled SDD lifecycle from canonical ownership and active delta through test-first implementation, consolidation, and archive."
---

# Common SDD Change Lifecycle Workflow

Use this workflow as the parent lifecycle for L1–L3 product/executable changes. L0 documentation and agent-configuration changes use repository-native validation without an SDD folder. Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT` to every production behavior change and `RULE-COMMON_INSIDE_OUT_DEVELOPMENT` to backend slices.

At any phase, follow `RULE-COMMON_CONTEXT_CONTINUITY` and `WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW` when the context trigger applies. In Devin Desktop, prepare the checkpoint and continuation prompt for the user to open a fresh session; resume the same change, branch/worktree, and recorded approvals after verifying repository state.

## Phase 1: Discover And Classify Read-Only

Invoke `WORKFLOW-COMMON_SDD_SPEC_WORKFLOW` to identify:

- canonical capability owner under `specs/capabilities/`;
- `canonical_action: create | modify | not_affected`;
- `change_action: create_delta | compact_change`;
- L1, L2, or L3 artifact profile;
- ADDED/MODIFIED/REMOVED behavior, non-goals, risk, rollback, documentation, and tests;
- execution mode and conditional artifact triggers.

Do not use `new-linked-spec`. A verified canonical owner evolves through consolidation of a new active delta.

## Phase 2: Approve Complete Plan And Create Active Change

After the single human approval of the complete spec, tests, implementation scope and verification plan, create only:

- L1: `change.md`;
- L2: `change.md`, `delta.md`, `design.md`, `tasks.md`;
- L3: L2 plus `traceability.yaml`, `verification.md`, `security-review.md`, and `rollout.md`.

Create `parallel-tracks.md`, `workflow-routing.md`, handoffs, checkpoints, snapshots, contracts, mutation reports, or E2E reports only when their independent triggers apply. Default execution is sequential and routing is inline.

In Devin, first apply [change branch and PR delivery](../../devin/change-branch-delivery.md): create the change's isolated feature branch from the recorded `staging` tip before creating these artifacts or writing tests or code.

## Phase 3: Define Test-First Tasks

Invoke `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` for every behavior change before defining executable tests. It owns business value, examples, Given/When/Then meaning, and scenario quality; language and boundary workflows may only specialize execution.

For each behavior partition, record:

- requirement/acceptance title and stable IDs where useful;
- lowest correct test type, layer/scope, path, standalone command, and expected RED reason;
- mapped production files and scoped Gate 3;
- one concrete outcome, done condition, dependencies, verification command, and next step;
- domain/business-policy and canonical layer scope for backend behavior.

Traceability is direct in L1, compact in L2 `tasks.md`, and exhaustive in L3 `traceability.yaml`.

Record one executable `primary_workflow` for implementation and every applicable `supporting_workflow` by canonical ID. Select `WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW`, `WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW`, `WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW`, or `WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW` when it matches the actual runtime. Otherwise select `WORKFLOW-COMMON_SDD_IMPLEMENT_CHANGE_WORKFLOW` and the repository's real test/build conventions. Add REST, Lambda, SNS, SQS, API-client, pipeline, or refactor workflows only when that boundary or work type is affected.

## Phase 4: RED, Technical Gate 3, GREEN, BLUE

The approved plan authorizes these steps. Execute one partition at a time without another human approval:

1. Application RED first with hand-written outgoing-port doubles -> invoke `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` as automated Gate 3-APPLICATION. Keep the Application task open while its required Domain policy is missing.
2. Derive required Domain RED from the use case -> pass automated Gate 3-DOMAIN -> minimum Domain GREEN -> mandatory BLUE -> `LAYER-GATE-DOMAIN`; then resume Application GREEN/BLUE -> `LAYER-GATE-APPLICATION`. For Domain-only scope, record `application: not_affected` and start Domain RED directly.
3. Boundary RED -> pass automated Gate 3-BOUNDARY before outer production when a public/resource/component boundary changes.
4. Infrastructure -> Interface -> Composition GREEN in that order, using only files mapped to the approved test; complete BLUE for each opened outer layer before its layer gate.

If another production responsibility appears, stop and open a new RED cycle. Manual QA, build, lint, typecheck, or coverage never substitutes for RED.

## Phase 5: BLUE And Verify

Invoke the critical-E2E gate for every L3 change; only its existing owner-approved HBK Web App frontend-only evidence route may substitute unit/component results for an unavailable browser journey.

Complete behavior-preserving BLUE for mapped production and test code while relevant tests remain green. BLUE must record the production/test refactor, `< 150` physical-line inventory, Value Object decision, Clean Architecture/SOLID/CQRS review, and post-refactor commands. Run:

- focused unit/component and applicable integration scopes;
- local deployment/startup and affected-behavior checks through the running application, following the local deployment gate in [common SDD agentic discipline](../rules/common-sdd-agentic-discipline.md#local-deployment-before-stg-and-pr-creation); record commands, entry point, results, and user testing instructions before final review, STG deployment, or PR creation; if local execution is unavailable, ask the user how to proceed and keep STG/PR blocked pending resolution or an explicit user decision;
- build/typecheck/lint/format and architecture checks;
- `WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW` through `RULE-COMMON_SDD_DOCUMENTATION_GATE` for every L1-L3 change, recording updated surfaces or an explicit no-change reason;
- `WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW` for every L1-L3 change and complete any routed category refactor before continuing;
- `WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW` for every L1-L3 final scope review, with deep trust-boundary evidence when applicable;
- `WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW` when selected by the risk matrix, including every L2/L3 production change;
- `WORKFLOW-COMMON_SDD_MUTATION_GATE_WORKFLOW` for L2 non-trivial logic and every L3 change;
- `WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW` for every L3 change;
- performance and rollout checks when selected by risk or acceptance criteria.

Store evidence in the profile's existing artifacts. Do not create `not_affected` files; record concise results inline.

Use the evidence ownership and capture policy in [Common SDD Spec Structure](../rules/common-sdd-spec-structure.md#evidence-capture). Final review and archive link to the owning evidence rather than copying commands or transcripts.

## Phase 6: Converge And Final Review

Converge code, tests, contracts, documentation, delta, design, tasks, and applicable governed evidence. Invoke `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW` and show:

- exact canonical merge;
- test-first RED/GREEN/BLUE and gate evidence;
- conditional artifacts used/omitted with reasons;
- stable canonical and dated archive paths;
- `context_scope: existing | initialize | none`.

Obtain the single final human approval of the completed task and exact canonical merge before canonical mutation.

## Phase 7: Consolidate And Archive

Invoke `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`:

- merge the approved delta into stable `specs/capabilities/<capability>/spec.md` paths;
- update durable contracts and `specs/index.md`;
- move the active folder to `specs/changes/archive/<YYYY>/`;
- prove no active duplicate remains;
- invoke the context-snapshot workflow only for `existing` or justified `initialize`.

In Devin, after archive validation succeeds, complete the same change's commit, push, and PR to `staging` under [change branch and PR delivery](../../devin/change-branch-delivery.md). Report the verified PR URL with the archived path. A failed Git or PR step leaves delivery pending and must be reported explicitly.

In Devin, once the PR merge is verified or the user explicitly closes the change, perform that policy's final housekeeping step: stop only the change's owned processes, remove only its owned worktree with `git worktree remove`, and delete its local feature branch after merge verification, preserving unrelated work. Report exactly what was removed and what was intentionally preserved.

## Done

- Canonical specs contain current durable behavior, not task/gate transcripts.
- The archived change contains the full change evidence once.
- Required evidence scales L1–L3; optional operational artifacts were created only when triggered.
- Lifecycle state is metadata and no canonical/change folder was renamed for status.
