---
workflow_id: WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW
trigger: manual
description: "Create or update compact AI context, one indexed feature snapshot, and final-spec links before verified status."
---

# Common SDD Context Snapshot Gate Workflow

Run this last inside `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`, after every other required gate. It owns creation/update of durable AI context, one feature snapshot, its index, and final-spec links. Do not report `verified` until it passes against the final path.

A 60% context checkpoint is an in-progress handoff; this workflow publishes completion context.

## 1. Discover

Read only the minimum chain `context entry point/index -> latest relevant snapshot -> owning spec`, then inspect final verification, change summary, contracts, docs, and diff. Never load all historical snapshots.

Record `context_scope: existing | initialize | none`:

- `existing`: any AI-context/snapshot convention exists; update it.
- `initialize`: reusable behavior, contract, architecture, command, or operational knowledge was created but no convention exists; create `specs/context/README.md`, `ai-snapshots/index.md`, and the snapshot.
- `none`: neither condition applies; record evidence. Do not create ceremonial files.

## 2. Create Or Update

Update durable AI context with current capability/contract, ownership, canonical paths/commands, constraints, and active risks. Exclude full specs, chat/task logs, reasoning, obsolete decisions, secrets, and personal data.

Create or update one snapshot from `common/templates/ai-context-snapshot.md` (<150 physical lines). Include canonical IDs/titles, status and actual spec path, date/revision, outcome/contract, ownership delta, authoritative commands/results, gate results, residual risk, and supersession.

Preserve historical outcomes. Fix broken metadata/paths explicitly; when replacing a snapshot, set the new `supersedes` and old `superseded_by`, mark the old one `superseded`, and keep both indexed. Update the <150-line index so lookup remains `index -> one snapshot -> owning spec`:

```text
| snapshot_id | status | feature_id | snapshot | spec |
| SNAP-* | verified | FEAT-* | relative snapshot link | relative final-spec link |
```

## 3. Validate Final State

Require:

- all referenced paths exist;
- unique IDs; every snapshot indexed exactly once; only one current snapshot per feature;
- canonical metadata only (reject `completed_path`, `completed_spec`, and `final validation evidence_id`);
- status, `spec.md`, folder suffix, source revision/reviewed diff, current repository behavior, and evidence agree;
- no `TBD`, stale path/ID, secret, credential, personal data, or chain-of-thought;
- snapshot and index each remain <150 physical lines.

Any later code, contract, spec, documentation, test, gate, or path change resets this gate.

When available, run:

```bash
bash <agent-rules-root>/tools/validate-ai-context.sh \
  --root <project-root> \
  --snapshot specs/context/ai-snapshots/<snapshot>.md
```

## 4. Record

Record in `verification.md` and `change-summary.md`:

```yaml
context_snapshot_gate: passed
context_scope: existing
ai_context_action: updated | not_affected
snapshot_action: created | updated | superseded | not_applicable
snapshot_path: specs/context/ai-snapshots/<snapshot>.md | not_applicable
snapshot_index: specs/context/ai-snapshots/index.md | not_applicable
final_spec_path: specs/features/<final-path>
source_revision: <revision-or-reviewed-diff>
validation_commands:
  - <command>
residual_context_risk: none | <risk>
```

Use `blocked` when required context is stale, missing, ambiguous, unindexed, or broken.

## Done

- Applicable durable AI context, snapshot, index, final spec, and repository state agree; otherwise evidence supports `context_scope: none`.
- When snapshots apply, an AI can identify the current one from the index without loading unrelated history.
- `CONTEXT-SNAPSHOT-GATE: passed` is recorded against the final spec path.
- `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW` may now report the spec as verified.
