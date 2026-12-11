---
rule_id: RULE-COMMON_SDD_AGENTIC_DISCIPLINE
trigger: always_on
description: "Spec-Driven Development constitution for agentic work: spec-first, inside-out TDD, deterministic checks, and convergence."
---

# Common SDD Agentic Discipline

Use this rule as the constitution for all feature work, bug fixes, refactors, and reviews. The code serves the specification. The agent does not redefine success after implementation begins. Classify the change with `common-change-risk-classification.md` first so evidence scales without weakening the rules.

Before implementation, split behavior work into small `T-* — <action and outcome>` microtasks in the artifact owned by the selected L1–L3 profile. Each microtask has one behavior partition or boundary, one owner, one done condition, and one narrow verification command. Record the classified RED and scoped Gate 3 decision before GREEN, and the resulting GREEN/BLUE evidence, outcome, and next action when the microtask closes. Update the active change at a blocker, material plan change, handoff, or context checkpoint. Keep relevant failed evidence, but do not write a narrative for every routine command or retry. If context usage reaches 60%, invoke `WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW`, stop starting new tasks, update the active change, and leave a resumable checkpoint; do not create unrelated routing, parallel, or snapshot files merely for continuity.

## Non-Negotiable Loop

Every behavior-changing task follows this order, `RULE-COMMON_TEST_FIRST_DEVELOPMENT`, and `RULE-COMMON_INSIDE_OUT_DEVELOPMENT` when backend layers are involved. Risk classification selects additional evidence and scope-specific checks; it never authorizes skipping test classification, plan approval before RED, or the layer-gate sequence for executable behavior:

1. **Discover read-only**: identify canonical capability ownership, classify L0–L3 risk, choose `canonical_action` plus `change_action`, and propose only the profile and conditional artifacts that have real triggers.
2. **Human approval A - Approve the complete plan and tests**: show canonical ownership, risk, proposed spec delta, BDD examples, tasks, test types/scopes/commands, expected RED, mapped production files, verification and rollback. One approval authorizes writing the named active spec, tests and mapped production implementation; do not write under `specs/` or start executable behavior work before it.
3. **Create the active change**: after approval, write the L1, L2, or L3 profile under `specs/changes/active/`. For every behavior partition record acceptance, lowest correct test type/layer/scope, test path/command, expected RED reason, and mapped production files. Keep the canonical spec unchanged until final consolidation.
4. **Execute the approved test plan**: create and run the planned RED without a second human prompt. A scoped technical check of actual RED evidence must pass before the mapped GREEN for each affected layer.
5. **Application RED first**: when affected, write the use-case RED with required application-owned contracts and hand-written outgoing-port doubles, then invoke Gate 3-APPLICATION. Keep this task open while required Domain behavior is missing; do not prebuild Domain.
6. **Domain and Application completion**: derive focused Domain RED from that use-case need; invoke Gate 3-DOMAIN, implement Domain GREEN/BLUE, and pass `LAYER-GATE-DOMAIN` when affected. Then resume Application GREEN/BLUE and pass `LAYER-GATE-APPLICATION`. Domain-only changes record `application: not_affected` and begin at Domain RED.
7. **Conditional Boundary RED**: only after the core gate and only when outer production is affected, create the executable acceptance/HTTP/message/component test, confirm the intended missing outer behavior, invoke Gate 3-BOUNDARY, and pass `LAYER-GATE-BOUNDARY-RED`. Otherwise run existing boundary evidence as GREEN verification and record the scope `not_affected`.
8. **Outer layers**: when affected, implement and pass gates for infrastructure, delivery interfaces, and module-owned composition/IaC, in that order. Make the boundary test green through the real composition root and required local resources.
9. **Refactor**: improve each opened layer only while its tests are green; preserve inward dependencies and record the evidence.
10. **Verify**: run targeted unit tests, backend integration scopes, required critical E2E/mutation checks, architecture checks, and quality gates. Complete the local deployment and testing gate below before final review, any STG deployment, or PR creation.
11. **Documentation Gate**: invoke `WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW` for every SDD change through `RULE-COMMON_SDD_DOCUMENTATION_GATE`; record the updated surfaces or the explicit no-change outcome before final gates.
12. **Clean Up Gate**: invoke `WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW`, review every created/modified file, and perform all required behavior-preserving refactors through the refactor lifecycle.
13. **Security Gate**: invoke `WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW`, review the changed trust boundaries and identity role, and prove no unresolved security findings remain.
14. **Coverage Gate**: invoke `WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW` when required by risk and prove at least 90% aggregate coverage across the project production scope when production code is in scope, with no affected-scope regression.
15. **Converge**: update the selected profile, contracts, docs, and applicable gate evidence so they match the final code and tests.
16. **Human approval B - Final review**: after all tests and risk-selected checks pass, invoke `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW` and obtain explicit approval for the final task, exact canonical merge and archive target.
17. **Consolidate And Archive**: invoke `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`; merge the approved delta into stable canonical capability paths, update `specs/index.md`, and move the active change to the dated archive.
18. **Conditional Context Gate**: invoke `WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW` only for `context_scope: existing | initialize`. `context_scope: none` creates no snapshot artifacts.
For a reported defect, invoke `WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW` before this lifecycle. Reproduce and classify it as a production, spec-contract, test/harness, flaky, HTTP/local-resource, or duplicate/non-reproducible defect. Never weaken the acceptance contract; correct it through a new active delta and preserve the transition in Git and the archive.

If a repository has no acceptance harness yet, create only the minimum behavior-free test harness needed for the selected RED and record those harness files. Then use the closest executable owning boundary: backend `integration/http`, `integration/infrastructure`, or frontend component/page interaction test. Manual QA may supplement executable evidence but cannot unlock production code.

When a project keeps AI context or snapshots, load the index and only the latest relevant snapshot, then confirm it against the canonical spec, active change, and repository state. Never load every historical snapshot by default.

## Local Deployment Before STG And PR Creation

For executable changes, deploy or start the changed application locally using the project's established commands and required local dependencies. Exercise the affected behavior through the running application's real entry point before deploying to STG (staging) or creating a PR, including a draft PR. Build, lint, unit tests, and CI results alone do not satisfy this gate. An existing integration harness may satisfy it when it starts the changed application and exercises that behavior locally; do not repeat equivalent successful execution unnecessarily.

Discover the local procedure in the repository's `AGENTS.md`, README, scripts, Makefile, Compose, or runtime configuration, and include it in the verification plan. Record the tested code revision or working-tree state, startup/deployment commands, local URL or equivalent entry point, scenarios, results, and how the user can test locally in the existing verification artifact. Refresh affected evidence after subsequent executable changes. Keep the application available for user testing when practical and report its status.

If no local deployment method exists, the available method cannot run, or required local dependencies/configuration are missing, stop STG deployment and PR creation and ask the user how to proceed. Explain the concrete blocker and available options; do not silently skip local testing, invent a successful result, or substitute STG. Continue independent work while awaiting the answer. Proceed past the blocked gate only after resolving it or receiving the user's explicit decision for this change.

Documentation-only and agent-configuration changes that do not affect executable behavior use repository-native checks; record why local deployment is not applicable. Passing this gate grants no additional authority to deploy to STG or merge.

## Dynamic Spec Contract

The canonical capability spec is living current truth; the active change is the mutable proposal. At every microtask boundary, compare evidence with the approved delta and design. If discovery materially changes behavior, contracts, trust boundary, risk, test strategy, or production scope beyond the approved plan, pause and show evidence, impact, a revised plan, affected technical checks, and resume action. Renew plan approval for that delta, update the selected profile and repeat affected checks. Routine test or harness corrections inside the approved plan continue without a human prompt. Git records active-change revisions; do not create a history file per adjustment.

## SDD Artifacts

Prefer small, reviewable artifacts over large ceremonial documents. Create only the artifacts needed for the risk and scope.

Use exactly the risk profile in `RULE-COMMON_SDD_SPEC_STRUCTURE`:

- L0: no SDD folder;
- L1: one compact `change.md`;
- L2: `change.md`, `delta.md`, `design.md`, and `tasks.md`;
- L3: L2 plus governed traceability, verification, security, and rollout evidence.

Stable requirements, tests, tasks, and decisions retain human-readable titles. Acceptance remains observable and design remains business-led; executable implementation starts with Application RED and derives Domain work from it. Store security, clean-up, RED/GREEN, routing, and verification evidence inside the required profile files unless L3 or genuine complexity makes a separate artifact necessary.

Operational files are conditional: parallel tracks only for actual concurrency, workflow routing only for ambiguous/multiple workflows, handoffs only for ownership transfers or L3 independent review, checkpoints only at the context threshold, and final snapshots only for `context_scope: existing | initialize`.

## Acceptance Test Discipline

- Use `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` as the single source for BDD value, examples, language, and scenario quality.
- Acceptance scenarios describe observable behavior from User Stories, not private classes, methods, tables, or implementation details.
- Specs use BDD Given/When/Then language. Avoid implementation prose in the acceptance section.
- Acceptance tests must use a stable public boundary or acceptance harness when one exists.
- Do not loosen, delete, or rewrite acceptance scenarios to make implementation pass unless the user/product owner explicitly verifies the changed intent.
- For protected specs or locked scenarios, request verification before changing them.
- Keep traceability at the selected risk depth: direct requirement-to-test for L1, compact task mapping for L2, and exhaustive mapping for L3.

## TDD Discipline

- Tests come before production code for every behavior change.
- Select the test type before writing it: use unit for owned pure policy, component for frontend interaction, integration for real public/resource boundaries, contract for executable CI/IaC/schema/config policy, and risk-selected E2E only as supplemental evidence.
- A Domain/Application unit-level test is mandatory before editing core production behavior. For a pure infrastructure, delivery-interface, or composition change, the closest executable boundary test is the required prior evidence; acceptance evidence alone never authorizes production changes.
- Each behavior-proving test has a stable `TEST-*` ID in the profile's mapping; only L3 requires `traceability.yaml`.
- Test code must use ATDD style: test names and scenarios express Given/When/Then behavior, and executable tests use the exact `// Arrange`, `// Act`, and `// Assert` sections defined by `common-test-assertion-structure.md`.
- Each RED → GREEN → BLUE cycle covers one behavior partition; do not combine unrelated rules into one failing test or implementation step.
- Record concise RED, GREEN, and BLUE evidence in the profile's `change.md`, `tasks.md`, or L3 `verification.md`; BLUE includes production/test refactoring, value-object decision, Clean Architecture/SOLID/CQRS review, `< 150` physical-line inventory, and reproducible post-BLUE commands.
- Unit tests drive domain/application design after the abstract acceptance scenario exists. Executable public-boundary tests follow the green core and precede outer-layer production code.
- All assertion APIs (`assert`, `require`, `expect`, `Should`, or equivalents) stay in the test's `// Assert` section; BDD uses Given/When/Then, code uses exact `// Arrange`, `// Act`, and `// Assert` comments, and `// Act` has exactly one executable statement on one physical line that executes the layer-appropriate SUT/use case/public boundary.
- Test data uses fresh Object Mothers/Test Data Builders and scoped fixtures; application doubles replace only outgoing ports, while integration tests keep local infrastructure real and simulate only third-party APIs.
- Backend `integration/http` tests cover the real HTTP, message, CLI, or worker boundary when the task touches that boundary; `integration/infrastructure` tests invoke the Application use case and cover real adapter/resource wiring. Frontend component/page tests cover frontend boundaries.
- Domain tests use real domain values. Application tests use small hand-written doubles only for outgoing ports; language rules may prohibit external test libraries.
- If a unit test does not own the slice, use the closest correct executable component, integration, or contract boundary. The absence of a harness pauses production behavior work; it does not permit a manual-only exception.
- Avoid coverage theater: no tests that only instantiate DTOs, call getters, assert constants, or mirror implementation details.
- Prefer equivalence partitions, edge cases, property-style tests, and mutation-resistant assertions for important rules.

## Architecture Discipline

- Respect the local architecture as the primary constraint.
- Apply SOLID to keep responsibilities narrow, interfaces consumer-owned, and dependencies pointed toward stable policy.
- Use Clean Architecture boundaries for backend/domain work: domain and application must not depend on transport, persistence, framework, cloud SDK, UI, or deployment details.
- Keep Domain/Application naming abstract and provider-neutral as well as dependency-neutral: names such as `DynamoDB`, `Cosmos`, and `Kafka` belong in outer adapters/configuration, never in inner-layer files, packages, ports, DTOs, events, or errors. Name inner elements after business capabilities.
- Use CQRS where the project architecture expects it: commands change state, queries read state, and projections/mappings are explicit.
- Keep business decisions in domain/application/use case or the owning frontend behavior boundary. Adapters translate; they do not own policy.
- Open Application RED first, derive required Domain RED/GREEN/BLUE, complete Application GREEN/BLUE, then infrastructure, delivery interface, and composition/IaC. Do not create outer production code before the affected core passes its layer gates.
- Do not add speculative layers, ports, repositories, mediators, or factories unless they protect a current requirement, risk, or boundary in the spec.

## Parallel Agent Discipline

Before writes, check for independent sessions and apply [concurrent feature work](common-concurrent-feature-work.md), including registration even when this session is currently alone. Its shared registry coordinates features across sessions; the active change's tracks coordinate only that change. Concurrent feature writers require separate branches/worktrees, isolated or reserved runtime resources, and one integration owner.

Parallel work is allowed only when the active change defines it.

- Default to one agent and `execution_mode: sequential`; do not create `parallel-tracks.md`.
- For real concurrency, create `parallel-tracks.md` and increase `max_parallel_agents` only there.
- Each track must own explicit tasks and files/modules/contracts/spec sections.
- Each parallel wave must list exact task IDs and agent slots; implicit parallelism is not valid.
- No two agents may edit the same file, public contract, migration, generated artifact, or spec section at the same time.
- Merge tracks sequentially and rerun affected tests after each merge.
- One track owns final convergence of the required profile artifacts, documentation, canonical candidate, and archive transition.
- If a conflict appears, stop parallel work, reduce concurrency, and update the track plan before continuing.

## Refactoring Under SDD

Refactoring is behavior-preserving convergence, not a license to change scope.

- Refactor only after the relevant tests are green.
- For pure refactor tasks, add or identify characterization tests first.
- Make one structural change at a time and rerun the smallest relevant test set.
- Update specs, plans, tasks, architecture docs, or repository maps when the refactor changes structure or boundaries.
- Do not mix broad cleanup with behavior change unless the cleanup directly reduces risk for the current spec.

## Deterministic Feedback Controls

Instructions are not enough. Critical policies should have executable checks when practical:

- Acceptance tests for user-visible behavior.
- Unit tests for domain/application rules.
- Architecture/dependency tests for boundaries and cycles.
- Static OpenAPI/schema compatibility checks for public APIs/events when contracts exist.
- Lint/type/build checks for static correctness.
- Coverage thresholds for touched critical code.
- Mandatory final coverage gate at or above 90% for the complete project production scope when production code is in scope, with no affected-scope regression.
- Mandatory final security gate with no unresolved Critical/High findings and explicit handling of lower-severity exceptions.
- Mandatory final clean-up gate for names, ownership, Clean Code, SOLID, Clean Architecture, CQRS, duplication, complexity, Fowler refactoring evidence, and the strict <150-line limit for every in-scope maintained source, test, configuration, CI, and script file.
- CRAP/complexity checks when the ecosystem supports them.
- Route risk-based mutation through `WORKFLOW-COMMON_SDD_MUTATION_GATE_WORKFLOW` and critical E2E through `WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW`.
- Automated SDD/PR structural validation runs through `tools/validate-sdd-change.sh` when the repository uses this catalog.
- Context continuity is routed through `WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW`; `tools/create-sdd-context-checkpoint.sh` creates the append-only handoff when a context meter is available.
- Performance, security, and observability checks when those criteria are part of the spec.

When an additional deterministic quality check does not exist, record the manual verification performed and the risk that remains. This does not replace the executable RED required before production behavior.

## Two Human Approvals And Technical Gates

Every L1–L3 behavior or production-structure change has two human approval points:

1. **Plan and tests:** before writing the active spec or executable behavior, show the canonical owner and targets, risk, proposed delta, BDD examples, tasks, test IDs/types/scopes, exact RED commands and expected failures, mapped production files, layer order, quality/security checks, rollback, and conditional artifacts. Ask once for approval of this complete plan. That approval covers the named spec, test and implementation work.
2. **Final result:** after all applicable checks pass and evidence converges, show the final diff, test results, technical gate decisions, security findings and exceptions, canonical merge, and archive target. Ask once for approval of the completed task and consolidation through `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`.

Between these approvals, invoke `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` after each affected RED scope. Record `Gate 3-DOMAIN`, `Gate 3-APPLICATION`, or `Gate 3-BOUNDARY` as `passed | failed | blocked` with actual commands and reasons. This is an internal technical check and makes no human approval request. Production remains locked for a scope until its RED check passes; outer backend work still waits for `LAYER-GATE-APPLICATION`. Failure returns to the test or harness within the approved scope. A material change to behavior, trust boundary, risk, test strategy, or production scope requires a revised plan and renewed plan approval; routine execution and handoffs do not.

L0 catalog, documentation and agent-configuration work uses its risk matrix without an SDD folder or ceremonial approval.

## Mandatory Documentation Gate

Load `common-sdd-documentation-gate.md` for L1–L3 SDD work. Route a documentation task to `WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW` after implementation and test verification and before final review. If no project documentation surface is affected, record `no_documentation_change_reason` once in `change.md` or L3 `verification.md`; never create extra files solely for a no-change result.
