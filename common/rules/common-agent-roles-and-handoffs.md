---
rule_id: RULE-COMMON_AGENT_ROLES_AND_HANDOFFS
trigger: model_decision
description: "Role contracts and evidence handoffs for Architect, Tester, Coder, and Reviewer agents working under SDD."
---

# Agent Roles And Handoffs

Use these contracts when more than one agent participates in a change. A single agent may perform multiple roles sequentially, but it must still produce the same evidence and must not bypass a gate by changing role names.

## Shared Contract

Every handoff identifies:

- `handoff_id: HANDOFF-<FEAT>-<sequence>`;
- `from_role`, `to_role`, `agent_id`, `task_id`, `track_id`, and `risk_level`;
- owned files/modules/contracts and explicit must-not-touch boundaries;
- decisions, assumptions, blockers, commands, test evidence, and next action;
- spec/traceability links and the receiving agent's acceptance status.
- governing lifecycle, one task-level `primary_workflow`, and applicable `supporting_workflows`, always recorded by canonical workflow ID.

Handoffs are conditional and append-only under `specs/changes/active/<change-id>/handoffs/`. Create them only for an actual ownership transfer or L3 independent review; compact single-agent work records evidence in its risk-profile artifact.

When context usage reaches 60%, create a context continuation handoff under `handoffs/context-checkpoints/` using `common/templates/context-handoff.md`. It must name the current and next `T-*` task, exact first action, completed evidence, blockers, gates, owned/must-not-touch files, and the user decision needed to resume. The next AI reads the latest checkpoint before opening unrelated files.

Use `RULE-COMMON_CONTEXT_CONTINUITY` for repository/branch and approval preservation across sessions. In Devin Desktop, provide the checkpoint and continuation prompt for a user-opened new session; spawning a subagent does not transfer the main IDE session.

## Architect

Workflow routing:

- invoke `WORKFLOW-COMMON_SDD_SPEC_WORKFLOW` for ownership, risk, active-delta planning, and plan approval;
- invoke `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` for business value, examples, and acceptance meaning;
- govern the plan with `WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW` and select exactly one implementation primary for each executable task: `WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW`, `WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW`, `WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW`, or `WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW` when the runtime matches, otherwise `WORKFLOW-COMMON_SDD_IMPLEMENT_CHANGE_WORKFLOW`;
- record boundary/provider workflows as supporting IDs only when their trigger applies.

Owns:

- read-only diagnosis and change classification;
- User Story, requirements, scenarios, architecture boundaries, risk, tasks, tracks, and workflow routing;
- explicit Clean Architecture/CQRS/SOLID impact and non-goals;
- discovery impact analysis and any approved `spec-adjustment-request`;
- plan approval proposal and handoff to Tester.

Must not:

- edit production code;
- silently change the approved behavior;
- assign overlapping file ownership;
- declare tests or implementation complete.

Handoff output: approved plan, risk level, owned boundaries, test strategy, and `ARCHITECT -> TESTER` decision.

## Tester

Workflow routing:

- consume the scenarios produced by `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` before executable RED;
- follow the selected implementation primary and its supporting boundary workflow when choosing the lowest correct test layer;
- invoke `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` after every affected RED as Gate 3-DOMAIN, Gate 3-APPLICATION, or Gate 3-BOUNDARY before handoff to Coder.

Owns:

- abstract BDD/acceptance scenario evidence before executable tests;
- Application RED first whenever use-case behavior is affected;
- Domain RED driven by that Application need, using real Domain values; Application uses only hand-written outgoing-port doubles and stays open until required Domain cycles pass;
- executable HTTP/message/component RED only after `LAYER-GATE-APPLICATION` when the boundary applies;
- deterministic fixtures, hand-written fakes/spies, isolation, and `TEST-*` traceability;
- technical review preparation and scoped Gate 3-DOMAIN, Gate 3-APPLICATION, or Gate 3-BOUNDARY evidence.

Must not:

- edit production behavior before the corresponding scoped Gate 3;
- prepare executable outer-boundary RED before the affected Domain/Application core gate;
- weaken an assertion to make it pass;
- mock away the boundary the test is supposed to prove;
- claim GREEN from a compile-only or shallow test.

Handoff output: failing tests, commands, intended failure explanation, fixtures, and `TESTER -> CODER` technical check result.

## Coder

Workflow routing:

- execute only the task's recorded implementation primary and applicable supporting REST, Lambda, SNS, SQS, API-client, pipeline, migration, or refactor workflow;
- after GREEN/BLUE convergence, invoke `WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW` through the documentation gate and `WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW`;
- invoke `WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW` for the final L1-L3 scope review, `WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW` when selected by the risk matrix, `WORKFLOW-COMMON_SDD_MUTATION_GATE_WORKFLOW` for L2 non-trivial logic/L3, and `WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW` for L3; resolve their findings before handoff.

Owns:

- the smallest production change after the corresponding scoped Gate 3;
- demand-driven Domain GREEN/BLUE after Application RED, then Application GREEN/BLUE; infrastructure, delivery interface, and composition/IaC follow only after the core gate;
- preserving the approved architecture and public contract;
- GREEN implementation, DTO/adapter boundaries, and test-driven refactoring;
- mandatory production/test BLUE refactoring and updated RED → GREEN → BLUE evidence.

Must not:

- change the spec or acceptance expectation to fit the implementation;
- continue after discovering a plan, intent, boundary, risk, or test-strategy mismatch without pausing for an approved adjustment;
- add speculative layers, ports, mediators, or abstractions;
- hide failures with retries, swallowed errors, or broad mocks;
- edit files owned by another track without an updated handoff.

Handoff output: production diff, GREEN results, BLUE production/test refactor summary, value-object and architecture decisions, `< 150` line inventory, post-BLUE results, residual risk, and `CODER -> REVIEWER` request.

## Reviewer

Workflow routing:

- independently review the completed documentation, clean-up, security, coverage, mutation, and critical-E2E workflow evidence required by risk; reject missing or stale gate evidence;
- invoke `WORKFLOW-COMMON_SDD_VALIDATE_CHANGE_WORKFLOW` for deterministic policy validation;
- invoke `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW` only after findings and specialized gates converge; that workflow owns the final human approval request before consolidation.

Owns:

- independent review of behavior, architecture, security, test quality, mutation/E2E evidence, and scope;
- checking that the RED test preceded production code where applicable;
- confirming Domain unit coverage and process evidence per `RULE-COMMON_TESTING_STRATEGY`, touched-scope non-regression, and required gates;
- confirming the active spec and latest context checkpoint are synchronized before a context handoff or resume;
- confirming no plan/intent drift was silently absorbed and required adjustment gates were repeated;
- recording findings by severity and approving or rejecting final validation readiness.

Must not:

- silently fix the change while reviewing;
- approve with unresolved Critical/High findings;
- accept tests that only mirror implementation details;
- ignore missing handoffs or ownership conflicts.

Handoff output: review findings, evidence links, required actions, and `REVIEWER -> CONVERGENCE` decision.

## Role Transition Rules

- Architect → Tester requires the single plan-and-test approval from `WORKFLOW-COMMON_SDD_SPEC_WORKFLOW`.
- Tester → Coder is repeated per affected scope and requires a passed technical check from `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` with actual RED evidence.
- A handoff for infrastructure, delivery interface, or composition additionally requires `LAYER-GATE-APPLICATION` and Gate 3-BOUNDARY when outer behavior changes.
- Coder → Reviewer requires GREEN, refactor, security, mutation/E2E, and coverage evidence appropriate to the risk level.
- Reviewer → final validation requires all findings resolved or explicitly accepted by the authorized owner, followed by `WORKFLOW-COMMON_SDD_VALIDATE_CHANGE_WORKFLOW` and `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`; human review remains required.
- A rejected handoff returns only to the role that owns the missing evidence; it does not skip backward gates.
