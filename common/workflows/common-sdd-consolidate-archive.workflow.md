---
workflow_id: WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW
trigger: manual
description: "Merge an approved active change delta into stable canonical capability specs, update the index, and archive the evidence."
---

# Common SDD Consolidate And Archive Workflow

Use this workflow only after `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW` approves the final evidence. It is the single owner of the active-change -> canonical-truth -> archive transition.

## Preconditions

- The active change lives at `specs/changes/active/<change-id>/` and declares risk L1, L2, or L3.
- Every artifact required by that risk profile is complete.
- The final code, tests, documentation, contracts, and change evidence agree.
- The final review explicitly approves each target `specs/capabilities/<capability>/spec.md` and its proposed delta.
- No unresolved blocker, task, finding, placeholder, or unapproved exception remains.

## Phase 1: Validate The Candidate

1. Read the active change and only the canonical capabilities it names.
2. Validate its risk profile and conditional artifacts.
3. Confirm every L1 `## Canonical Delta` or L2/L3 `delta.md` operation is `ADDED`, `MODIFIED`, or `REMOVED` and references a stable requirement or an explicitly new requirement.
4. Reject a `MODIFIED`/`REMOVED` entry whose target is missing or ambiguous.
5. Prepare, but do not yet publish, the merged canonical specs, contract updates, index rows, archive metadata, and optional context delta.

## Phase 2: Merge Into Canonical Truth

For each approved capability:

- create `specs/capabilities/<capability>/spec.md` when `canonical_action: create`;
- update the existing stable file when `canonical_action: modify`;
- apply the complete replacement text for `MODIFIED`, remove only explicitly `REMOVED` behavior, and add only explicitly `ADDED` behavior;
- keep current behavior concise and remove transient implementation/gate/task detail;
- set `status: current`, update `updated`, and record `last_consolidated_change`;
- update durable contracts and ADR links only when the change owns them.

Do not rename the capability directory for lifecycle state. Do not add per-change history files to the capability; Git and the archived change are the audit record.

## Phase 3: Update Index And Archive

Update `specs/index.md` so each affected capability has exactly one current canonical path and its latest archived change.

In the active change outcome, record:

```yaml
status: archived
canonical_paths:
  - specs/capabilities/<capability>/spec.md
archive_path: specs/changes/archive/<YYYY>/<change-folder>/
verified_at: <date>
source_revision: <revision-or-reviewed-diff>
context_scope: existing | initialize | none
```

Move the complete change folder to `specs/changes/archive/<YYYY>/<change-folder>/`. Preserve its evidence; only final outcome/link corrections may accompany the move. There must be no second active copy.

## Phase 4: Conditional Context Update

Invoke `WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW` only when:

- the repository already owns durable AI context (`context_scope: existing`); or
- the change introduced reusable cross-session operational knowledge and explicitly justified initialization (`context_scope: initialize`).

For `context_scope: none`, record the reason in the change outcome and do not create snapshot, index, routing, or handoff artifacts. When a snapshot applies, point it to the stable canonical spec and archived change.

## Phase 5: Validate The Published State

Verify:

- every canonical and archived path resolves;
- `specs/index.md` has one current row per affected capability;
- canonical current behavior equals the approved post-change contract;
- archived metadata references the actual stable canonical and archive paths;
- no active copy of the archived change remains;
- optional context links resolve when context is applicable;
- repository-native spec, link, and diff checks pass.

If any check fails, keep or restore the change as active and do not report archival success. Never leave a partially merged change represented as complete.

## Done

- Canonical specs describe what is true now.
- The completed change is absent from `changes/active/` and preserved once under `changes/archive/<YYYY>/`.
- The index resolves current capability truth and the latest archived evidence.
- Lifecycle state is metadata, not a path suffix.
- The next change can target the same canonical capability without creating another permanent feature spec.

For Devin delivery, continue with [change branch and PR delivery](../../devin/change-branch-delivery.md) after these checks pass. Report archival success and PR delivery as separate verified outcomes.
