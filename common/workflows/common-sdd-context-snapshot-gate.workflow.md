---
workflow_id: WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW
trigger: manual
description: "Conditionally update compact AI context after canonical consolidation when durable cross-session context is justified."
---

# Common SDD Context Snapshot Gate Workflow

Run this after `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW` only when `context_scope` is `existing` or justified `initialize`. It owns durable AI context, one capability snapshot, its index, and links to the stable canonical spec and archived change. It is not a universal SDD artifact or gate.

A 60% context checkpoint is an in-progress handoff and is independent from this optional completion snapshot.

## 1. Discover

Read only `context index -> latest relevant snapshot -> canonical capability spec -> latest archived change`. Never load all historical snapshots.

Classify:

- `existing`: an AI-context/snapshot convention already exists; update it.
- `initialize`: the change introduced reusable cross-session capability, contract, architecture, command, or operational knowledge; record the justification and initialize `specs/context/README.md`, `ai-snapshots/index.md`, and one snapshot.
- `none`: neither condition applies. Record the reason in the archived change outcome, stop this workflow, and create no context artifacts.

## 2. Create Or Update

Update durable AI context with current capability/contract, ownership, canonical paths/commands, constraints, and active risks. Exclude full specs, task/chat logs, private reasoning, obsolete decisions, secrets, and personal data.

Create or update one snapshot from `common/templates/ai-context-snapshot.md` (<150 physical lines). Include capability IDs/titles, `status: current`, stable canonical spec path, archived change path, date/revision, outcome/contract, ownership delta, authoritative commands/results, applicable gates, residual risk, and supersession.

Preserve historical outcomes. When replacing a snapshot, link `supersedes`/`superseded_by`, mark the old one `superseded`, and keep both indexed. The index remains <150 lines:

```text
| snapshot_id | status | capability_id | snapshot | canonical_spec | archived_change |
| SNAP-* | current | CAP-* | relative snapshot link | stable canonical link | archive link |
```

## 3. Validate

Require:

- all canonical, archive, snapshot, and index paths resolve;
- unique IDs, one index row per snapshot, and one current snapshot per capability;
- canonical metadata only;
- snapshot status, canonical `spec.md`, archived change, source revision, repository behavior, and evidence agree;
- no placeholder, stale path/ID, secret, credential, personal data, or chain-of-thought;
- snapshot and index each remain <150 physical lines.

When available, run:

```bash
bash <agent-rules-root>/tools/validate-ai-context.sh \
  --root <project-root> \
  --snapshot specs/context/ai-snapshots/<snapshot>.md
```

Using `--snapshot` validates the requested snapshot, its capability and
supersession chain, links within those snapshots, and their index rows. The
context README remains a shared entry point and its links must resolve. Run
without `--snapshot` to audit every snapshot.

## 4. Record

Record in the archived change outcome or L3 `verification.md`:

```yaml
context_snapshot_gate: passed
context_scope: existing | initialize
ai_context_action: updated | initialized
snapshot_path: specs/context/ai-snapshots/<snapshot>.md
snapshot_index: specs/context/ai-snapshots/index.md
canonical_spec_path: specs/capabilities/<capability>/spec.md
archived_change_path: specs/changes/archive/<YYYY>/<change>/
source_revision: <revision-or-reviewed-diff>
validation_commands:
  - <command>
residual_context_risk: none | <risk>
```

Use `blocked` when applicable context is stale, missing, ambiguous, unindexed, or broken.

## Done

- Applicable durable AI context, snapshot, canonical spec, archived change, and repository state agree.
- An AI can identify the current snapshot without loading unrelated history.
- `CONTEXT-SNAPSHOT-GATE: passed` is recorded only for `existing` or `initialize`.
- `context_scope: none` remains a valid complete archival result without invoking this gate.
