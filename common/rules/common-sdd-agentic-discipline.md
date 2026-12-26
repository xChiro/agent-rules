---
rule_id: RULE-COMMON_SDD_AGENTIC_DISCIPLINE
trigger: always_on
description: "Spec-Driven Development constitution for agentic work: spec-first, inside-out TDD, deterministic checks, and convergence."
---

# Common SDD Agentic Discipline

The specification defines success. Classify risk before selecting artifacts and
checks. This constitution routes to procedure owners; it does not duplicate them.
Use [phase loading](../phase-loading.md) to read complete applicable sources before
acting. A pack is context, never permission, a substitute for approval or a gate.

## Plan And Authority

Discover read-only: canonical capability owner, current checkout, active change,
constraints and risk. Follow `RULE-COMMON_CHANGE_RISK_CLASSIFICATION` and
`RULE-COMMON_SDD_SPEC_STRUCTURE`; create only triggered artifacts. L0 uses native
checks without an SDD folder. L1–L3 retain the selected profile and stable IDs.

Approval A covers the complete plan: proposed delta, BDD examples, tasks, test
IDs/types/scopes, RED commands and expected failures, mapped production files,
layer order, verification, security and rollback. Obtain it before writing the
active spec or executable behavior. The approval authorizes the named work;
routine execution, harness repairs and technical gates need no new human prompt.
Material changes to behavior, contracts, trust boundaries, risk, test strategy or
production scope require evidence, a revised plan and renewed approval.

Use `WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW` as the lifecycle owner and
`WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` for actor-visible acceptance. Keep
canonical specs unchanged until approved consolidation. Never loosen locked
acceptance to make implementation pass; verify changed intent with its owner.
Reported defects start with `WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW`.

## Implement One Behavior At A Time

Record small titled `T-*` tasks with one behavior/boundary, owner, done condition,
narrow command and production mapping. Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT`
and backend `RULE-COMMON_INSIDE_OUT_DEVELOPMENT`: **Application RED first** when
Application is affected; derive Domain work, complete core layer gates, then
conditional boundary RED, infrastructure, interface and composition. Domain-only
work records Application not affected. Never prebuild an outer layer.

Invoke `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` for each affected RED
scope before its GREEN. Gate 3 is a scoped technical decision, not a human prompt.
Production stays locked until its actual RED passes. A missing harness permits
only behavior-free setup, never manual-only authorization of production.

Use the assertion, data/double and isolation rules for executable tests; business
intent uses Given/When/Then. BLUE reviews production and test code, value objects,
Clean Architecture/SOLID/CQRS and strict `< 150` physical lines per maintained file.
Record commands and RED/GREEN/BLUE outcomes once in the existing profile artifact;
retain relevant failures, not a narrative of every command. Update at task closure,
blocker, material scope change, handoff or context checkpoint.

## Architecture And Verification

Respect local architecture and `RULE-COMMON_ARCHITECTURE_GUARDRAILS`. Inner business
policy and names are provider-neutral; adapters translate, composition wires.
Do not add speculative layers or mix unrelated cleanup into the approved slice.
Refactor behavior-preservingly only with the relevant tests green.

Before final review, run applicable native tests, architecture/static checks and
risk-selected mutation/critical E2E. Coverage and process planning are owned by
`RULE-COMMON_TESTING_STRATEGY` and `WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW`.
Complete `WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW`,
`WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW` and the documentation gate through
`RULE-COMMON_SDD_DOCUMENTATION_GATE`. Missing or failed evidence remains visible;
never invent success or silently waive a check. Deterministic checks take priority
where available; manual inspection cannot replace required executable evidence.

## Local Deployment Before STG And PR Creation

For executable changes, start/deploy the changed application locally with its
established dependencies and exercise the affected real entry point before STG
or any PR, including a draft PR. Build, lint, unit tests or CI alone do not suffice.
An existing integration harness satisfies this when it actually starts and tests
the same changed application/boundary; reuse equivalent successful evidence.

Discover commands in AGENTS/README/scripts/Makefile/Compose/runtime configuration.
Record tested revision or working state, startup commands, entry point, scenarios,
results, how the user can test, and current availability. Refresh affected evidence
after executable changes; keep the application available when practical.

Missing local procedure, configuration, dependency or failed startup blocks STG
and PR creation. Explain the concrete blocker and options, ask the user's decision
for this change, and continue independent work. Pass only after resolution or an
explicit user decision. Do not substitute STG. Docs/agent configuration without
executable changes use native checks with a reason local deployment is inapplicable.
This gate grants no deployment or merge authority.

## Convergence And Continuity

Approval B follows passing checks and `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`:
show final diff, gate evidence, findings/exceptions, exact canonical merge and
archive target. Then use `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`.
Snapshots use `WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW` only for an
existing/initialize context scope. Do not manufacture continuity artifacts.

Before writes register even solo ownership under `RULE-COMMON_CONCURRENT_FEATURE_WORK`.
Default to sequential work. Actual parallel tracks require approved task/file
ownership, isolated resources and a single integration owner; no overlapping
writers or implicit delegation. Preserve unrelated work and recorded approvals.

At 60% context, stop starting tasks and invoke
`WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW` under
`RULE-COMMON_CONTEXT_CONTINUITY`. Load only the latest relevant checkpoint and
confirm it against live specs and Git; never preload historical snapshots.
Do not send proprietary context to external models without the required consent.
