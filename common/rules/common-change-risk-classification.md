---
rule_id: RULE-COMMON_CHANGE_RISK_CLASSIFICATION
trigger: always_on
description: "Risk classification and quality-gate matrix for scaling SDD evidence without weakening architecture or test discipline."
---

# Change Risk And Artifact Profile Classification

Classify the change during read-only discovery before choosing artifacts, tests, gates, or execution tracks. The highest applicable level wins. Risk selects both verification depth and the maximum required artifact profile from `RULE-COMMON_SDD_SPEC_STRUCTURE`; it must not create empty evidence files.

## Levels

### L0 — Documentation And Agent Configuration

Examples: Markdown, rules, workflows, skills, comments, formatting, repository maps, or non-executable documentation.

Required for a catalog/documentation-only change with no executable behavior change:

- documentation/link validation;
- `bash tools/validate-agent-catalog.sh` when rules, workflows, skills, or catalog documentation change;
- `git diff --check`;
- shell/YAML/JSON syntax checks when those files change.

Artifact profile: no active SDD change folder and no capability-spec mutation unless product behavior actually changes. The commit/PR diff is the evidence. No product acceptance, unit, HTTP, E2E, mutation, security, snapshot, or coverage gate is required for L0.

### L1 — Low-Risk Local Behavior

Examples: isolated presentation changes, copy, styling, a local component refactor with characterization coverage, or non-critical configuration.

Required for a production or executable behavior change:

- one compact `specs/changes/active/<change-id>/change.md` when behavior changes; a behavior-preserving refactor may record `canonical_scope: not_affected` in the same file;
- focused executable unit/component/integration/contract test selected through `RULE-COMMON_TEST_FIRST_DEVELOPMENT`; manual QA may supplement it but cannot replace it;
- typecheck/lint/build and relevant accessibility checks;
- RED → GREEN → BLUE evidence when production behavior changes; a standalone `red-green-blue.md` is optional when the risk-profile artifact already contains it.

E2E, mutation, security, and full HTTP integration are conditional on the touched boundary. The two human SDD approvals and technical checks still apply to behavior changes; risk selects additional evidence, not permission to edit production code before the corresponding inside-out RED and scoped Gate 3.

### L2 — Business, API, Persistence, Orchestration, Or Integration Behavior

Examples: domain/application rules, commands, queries, DTO contracts, persistence adapters, messaging, public endpoints, shared state, or non-critical user workflows.

Required:

- the standard four-file change profile: `change.md`, `delta.md`, `design.md`, and `tasks.md`;
- BDD acceptance scenario and executable acceptance/public-boundary evidence;
- focused unit/component test written and RED before production code;
- HTTP integration when a public or local-resource boundary changes;
- Domain production coverage ≥90% from unit tests and no affected Domain regression;
- coherent integration/E2E process plan per `RULE-COMMON_TESTING_STRATEGY`, without a percentage target for those suites;
- mutation gate for non-trivial business logic;
- security review when a trust boundary changes;
- role contracts and handoffs for multi-agent work.

L2 traceability is compact in `tasks.md`: requirement -> test-first task -> test path/command -> mapped production files. It does not require `traceability.yaml`, `workflow-routing.md`, `parallel-tracks.md`, handoffs, or AI snapshots unless their independent triggers apply.

### L3 — Critical Or High-Impact Behavior

Examples: authentication, authorization, tenant isolation, payments, financial values, destructive operations, migrations, data loss, concurrency/idempotency, secrets, public security contracts, or critical end-to-end journeys.

Required:

- all L2 evidence;
- governed artifacts `traceability.yaml`, `verification.md`, `security-review.md`, and `rollout.md`;
- executable Gherkin-backed E2E through the real user/public boundary;
- mandatory mutation testing with no unexplained surviving mutants;
- security gate with explicit trust-boundary evidence;
- performance/concurrency/rollback evidence when relevant;
- independent Reviewer handoff before final validation;
- Domain production coverage ≥90% from unit tests and risk-selected critical-process integration/E2E evidence per `RULE-COMMON_TESTING_STRATEGY`.

## Gate Matrix

| Gate | L0 | L1 | L2 | L3 |
| --- | --- | --- | --- | --- |
| SDD artifact profile | none | one compact `change.md` | four standard files | L2 plus governed evidence |
| plan approval and technical RED checks | no for catalog-only work; required if behavior emerges | required for production behavior | required | required |
| Final validation review | no | required for active changes | required | required |
| BDD acceptance | no | when behavior changes | required | required |
| Unit/component RED | no | required for behavior changes | required | required |
| Mandatory BLUE for production and tests | no | required for behavior changes | required | required |
| HTTP integration | no | boundary-dependent | boundary-dependent | required when applicable |
| Critical E2E | no | no | no unless escalated to L3 | required |
| Mutation testing | no | optional | non-trivial logic | required |
| Security review | no for non-SDD catalog work | scope review; deep evidence when boundary changes | scope review; deep evidence when boundary changes | required with trust-boundary evidence |
| Domain unit coverage | no | ≥90% when Domain affected | ≥90% when Domain affected | ≥90% when Domain affected |
| Integration/E2E process plan | no | boundary/risk-dependent | critical processes, success and relevant edges | critical journeys, success and relevant edges |
| Exhaustive `traceability.yaml` | no | no | no | required |
| Workflow routing file | no | only when ambiguous | only when ambiguous/multi-workflow | when governance requires it |
| Parallel tracks and handoffs | no | only when used | only when used | handoff required for independent review |
| Final AI snapshot | no | conditional | conditional | conditional |
| Role handoffs | no | only on transfer | multi-agent transfer only | Architect → Tester → Coder → Reviewer |

## Exceptions And Escalation

- Documentation-only work has no production-test requirement. Generated code, migrations, or emergency fixes still require the closest correctly classified executable RED before production behavior changes, plus any exception and compensating verification in the selected profile artifact.
- A missing test harness is not permission to skip evidence; use the closest deterministic boundary and document the gap.
- A change that crosses levels uses the higher level's gates.
- Never lower a level to avoid a failing gate.
- This risk matrix selects evidence such as coverage, mutation, and critical E2E. It does not authorize universal placeholder artifacts. Record not-applicable results inside an existing profile artifact.
- After final approval, L1–L3 changes consolidate through `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`; canonical capability paths remain stable and lifecycle status stays in metadata.
