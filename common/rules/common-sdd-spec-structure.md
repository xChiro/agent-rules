---
rule_id: RULE-COMMON_SDD_SPEC_STRUCTURE
trigger: model_decision
description: "Canonical capability specs, temporary change deltas, risk-scaled artifacts, and archive rules for SDD."
---

# Common SDD Spec Structure

SDD separates current truth from change evidence:

- `specs/capabilities/` contains one living canonical spec per business capability and answers **what is true now**.
- `specs/changes/active/` contains only the bounded work currently being proposed or implemented and answers **what is changing**.
- `specs/changes/archive/` preserves completed change evidence after its behavior delta has been merged into the canonical spec.
- `specs/decisions/` contains only durable decisions whose rationale would otherwise be lost; normal change history remains in Git and the archived change.

Do not create a permanent feature spec for every bug, refactor, UI adjustment, or iteration. A verified canonical spec remains editable through an approved delta. Never rewrite it to pretend the previous behavior did not exist: Git and the archived change preserve the transition.

## Canonical Layout

```text
specs/
├── constitution.md
├── index.md
├── capabilities/
│   ├── party-lifecycle/
│   │   ├── spec.md
│   │   ├── contracts/       # only when the capability owns durable contracts
│   │   └── decisions/       # capability-local ADRs only when needed
│   └── authentication/
│       └── spec.md
├── changes/
│   ├── active/
│   │   └── CHG-0123-add-party-visibility/
│   │       ├── change.md
│   │       ├── delta.md
│   │       ├── design.md
│   │       └── tasks.md
│   └── archive/
│       └── 2026/
│           └── CHG-0122-fix-party-invite/
└── context/
    └── ai-snapshots/        # optional; only when the repository owns this convention
```

Capability and change paths are stable. Lifecycle state belongs in frontmatter and indexes, never in a directory suffix. Do not rename a folder merely because `status` changes.

Legacy `specs/features/<number>-<slug>-<status>/` folders may remain read-only until the explicit migration phase. New work must not add another status-suffixed feature folder.

## Ownership And Change Actions

Discovery records two independent decisions:

```yaml
canonical_action: create | modify | not_affected
change_action: create_delta | compact_change | none
canonical_path: specs/capabilities/<capability>/spec.md | not_applicable
change_path: specs/changes/active/<change-id>/ | not_applicable
```

- `create + create_delta`: a new capability and its first behavioral change.
- `modify + create_delta`: an existing canonical capability owns an L2/L3 behavior change.
- `modify + compact_change`: an L1 local behavior change whose delta is a section of `change.md`.
- `not_affected + compact_change`: an L1 behavior-preserving refactor or executable configuration change.
- `not_affected + none`: L0 documentation or agent-configuration work.

There is no `new-linked-spec` action. A verified canonical owner is modified when the change is consolidated; the active delta and archive provide auditability.

Create a separate capability only when the requested behavior has a different business owner, vocabulary, lifecycle, or independently meaningful contract. Do not split by screen, endpoint, ticket, bug, repository layer, or implementation task.

## Artifact Profiles

The risk classification selects the maximum required evidence without forcing empty files.

### L0 — No SDD Change Folder

For documentation, comments, agent rules, catalog metadata, and other non-executable changes:

- do not create or update a capability spec unless documented product behavior actually changes;
- use the commit/PR diff plus repository-native validation;
- create an ADR only for a durable architectural or process decision.

### L1 — Compact Change

Required only when production or executable behavior changes:

```text
specs/changes/active/<change-id>/change.md
```

`change.md` contains metadata, intent/non-goals, compact canonical delta or `canonical_scope: not_affected`, acceptance criteria, design notes, test-first tasks, requirement-to-test mapping, commands/results, risks, rollback, and final decision. Do not split those sections into separate files.

### L2 — Standard Change

```text
specs/changes/active/<change-id>/
├── change.md     # why, scope, risks, approvals, outcome
├── delta.md      # ADDED/MODIFIED/REMOVED observable behavior and scenarios
├── design.md     # domain/architecture/contracts/data/test strategy/rollback
└── tasks.md      # test-first tasks plus verification evidence
```

The four files are the complete default. `design.md` records canonical layer scope when backend production is involved. `tasks.md` contains the requirement-to-test mapping and RED/GREEN/BLUE evidence; separate routing, traceability, verification, and RGB report files are not required.

Keep one authoritative location per fact in L2:

- `change.md`: intent, scope, risk, approval references, and final decision. Link to verification evidence instead of repeating commands or results.
- `delta.md`: observable requirements and BDD scenarios for the change. Reference them by ID from design and tasks.
- `design.md`: architecture and boundary decisions, test strategy, and rollback. Reference scenario and task IDs instead of copying their content.
- `tasks.md`: requirement-to-test mapping, commands and results, scoped Gate 3 decisions, and RED/GREEN/BLUE and final check evidence. Define shared test commands and production mappings once and reference them from each applicable task.

### L3 — Governed Change

L3 requires the L2 files plus:

```text
traceability.yaml
verification.md
security-review.md
rollout.md
```

Add `mutation-report.md`, `critical-e2e.md`, contracts, data models, research, or ADRs only when selected by the L3 risk or an actual boundary decision. L3 is the only profile requiring exhaustive requirement -> scenario -> task -> test -> contract/metric traceability.

## Conditional Operational Artifacts

These artifacts are triggered by execution conditions, not by the existence of a spec:

- `parallel-tracks.md`: only when two or more agents or independently merged tracks will execute concurrently. Sequential work records `execution_mode: sequential` in `change.md` or `tasks.md`.
- `workflow-routing.md`: only when multiple workflows apply or routing is ambiguous. Otherwise record `primary_workflow` and optional `supporting_workflows` in `change.md`.
- `handoffs/`: only when work actually changes agent/owner or L3 requires independent review.
- context checkpoints: only when context reaches the configured threshold and continuation is needed.
- final AI snapshot/index: only when the repository already owns durable AI context or the change creates reusable operational context that justifies initialization. `context_scope: none` is a complete result.
- `invariants.md`, contracts, schemas, diagrams, ADRs, and reports: only when their content cannot be expressed clearly in the profile's required files.

Do not create placeholder or `not_affected` files to satisfy a checklist. Record a concise `not_affected` field in an existing required artifact.

## Stable IDs And Titles

Use stable IDs for durable behavior and change evidence:

- capability: `CAP-<slug>` or an established project-local stable ID;
- change: `CHG-0123`;
- requirement: `REQ-<capability>-001` or a stable project-local equivalent;
- scenario: `SCN-<capability>-001` when scenarios require independent reference;
- task: `T-0123-001`;
- test: `TEST-0123-001`;
- decision: `ADR-0012`.

Every definition pairs its ID with a concise human-readable title. References may use the ID alone when the definition is linked or in the same artifact. Do not assign artifact IDs to every Markdown file; paths and Git identity are sufficient unless L3 governance or an external system requires them.

## Canonical Capability Spec

`specs/capabilities/<capability>/spec.md` contains only durable current behavior:

- capability purpose, actors, terms, and ownership;
- current requirements, invariants, state transitions, and observable scenarios;
- public contracts and non-functional constraints;
- links to relevant current ADRs and the latest archived changes;
- metadata including `status: current`, creation/update date, and last consolidated change.

It excludes implementation task lists, chat/handoff logs, RED/GREEN/BLUE transcripts, transient file lists, workflow routing, and repeated gate reports. Those belong to the active or archived change.

## Delta Contract

L2/L3 `delta.md`, or the L1 `## Canonical Delta` section, describes only the change:

```markdown
## ADDED

### REQ-party-lifecycle-007 — Allow leaders to hide a party

Observable requirement and Given/When/Then scenarios.

## MODIFIED

### REQ-party-lifecycle-002 — Discover visible parties

Complete replacement text for the requirement being modified.

## REMOVED

### REQ-party-lifecycle-004 — Publish every created party

Removal reason and compatibility impact.
```

Do not restate the entire canonical spec. A delta with no behavior change records `canonical_scope: not_affected` and is omitted for L0/L1 refactors, tooling, or documentation work.

## Traceability By Risk

- L1: `change.md` maps each acceptance criterion or requirement directly to at least one test and command.
- L2: `tasks.md` maps requirement -> test-first task -> test path/command -> production files. Scenario and workflow IDs are added only when they resolve ambiguity.
- L3: `traceability.yaml` exhaustively maps requirement -> scenario -> task -> test -> contract/metric, plus owners, gates, and evidence.

All profiles preserve the test-first contract from `RULE-COMMON_TEST_FIRST_DEVELOPMENT`: each production behavior partition identifies the correct test level, expected RED reason, passed technical Gate 3 scope, mapped production files, minimum GREEN result, and mandatory BLUE evidence for production/tests, value-object decision, architecture, `< 150` physical lines, and post-BLUE commands. Compact storage does not weaken the evidence.

### Evidence Capture

Put a result in its owning artifact once. In L1 use sections of `change.md`; in L3 link from `tasks.md` to recorded executions in `verification.md` and to the required governed artifacts. Preserve all required fields and traceability.

Reuse native test runner or CI evidence when available. Record the exact command, tested revision or working-tree state, observed result (including exit status when available), and a durable, reviewable reference or a concise sanitized excerpt. Do not paste successful raw logs, rely on temporary output as the only evidence, or put secrets or personal data in the change. An exit status is not a test failure classification, gate decision, or human approval.

## Workflow And Parallel Routing

Record one `primary_workflow` per change or task. Add supporting workflows at their owning phase. Create `workflow-routing.md` only when the routing cannot be understood from the required profile artifacts.

Default to `execution_mode: sequential`. When real parallel execution is approved, add `parallel-tracks.md` with `max_parallel_agents`, disjoint ownership, dependencies, waves, merge order, and one convergence owner. Handoffs are required only at actual ownership transfers or when L3 mandates independent review.

## Context Continuity

An active change is the continuation anchor. At the configured context threshold, stop starting new tasks and update the profile's required files. A context checkpoint records current/next task, repository state, commands, blockers, and resume action. It may link to optional routing/parallel files when they exist; it must not create them merely for the checkpoint.

Final snapshots are conditional. When applicable, they point to the stable canonical capability path and the archived change, not a status-suffixed feature folder.

## Consolidation And Archive

After final evidence is approved, invoke `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`:

1. validate the active change at its risk profile;
2. apply the approved L1 compact delta or L2/L3 `delta.md` to the canonical capability spec;
3. update durable contracts and `specs/index.md`;
4. record the canonical path and resulting revision in the change outcome;
5. move the active change unchanged to `specs/changes/archive/<YYYY>/<change-folder>/`;
6. update optional AI context only when its conditional trigger applies;
7. validate links and prove no active copy remains.

The archive is append-only after consolidation. Later work creates a new active change against the same canonical capability. Use an ADR for a superseding durable decision and link it to the prior ADR; do not manufacture per-change history files that duplicate Git and the archive.

## Verification And Convergence

Before consolidation:

- required artifacts for the selected profile exist and contain no placeholders;
- code, tests, delta, design, tasks, and evidence agree;
- each production file maps to a correctly classified RED/GREEN/BLUE cycle;
- conditional artifacts exist only when their trigger applies and are internally consistent;
- no unresolved blocker, in-scope task, security finding, or unapproved exception remains;
- documentation and risk-selected quality gates have passed;
- the proposed canonical merge is explicit and reviewable.

After consolidation:

- canonical specs describe current behavior without change-log noise;
- `specs/index.md` resolves every affected capability and its latest archived change;
- the archived change records `status: archived`, canonical path, verification decision, and source revision;
- paths remain stable and lifecycle status is metadata only.
