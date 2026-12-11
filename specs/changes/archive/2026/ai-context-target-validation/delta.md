---
change_id: ai-context-target-validation
artifact: delta
status: archived
updated: 2026-12-10
---

# Delta — BUG-AICTX-TARGET / REG-AICTX-TARGET

Owning scope: agent-rules AI-context tooling; `canonical_scope: not_affected`
for product capabilities.

## ADDED

- Scoped AI context validation contract: "With --snapshot, validate the
  requested snapshot, its capability and supersession chain, and the relevant
  links. Without --snapshot, audit all snapshots strictly."
- `tools/lib/validate-ai-context-scope.sh` — scope resolution library (GREEN).

## MODIFIED

- `tools/validate-ai-context.sh` — `--snapshot` runs validate only the
  selected snapshot, its capability's snapshots, its supersession chain, and
  relevant links; unscoped runs keep the strict all-snapshot audit.
- `common/workflows/common-sdd-context-snapshot-gate.workflow.md` — documents
  the scoped contract (GREEN).

## REMOVED

- Nothing.
