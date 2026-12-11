---
change_id: ai-context-target-validation
artifact: design
status: archived
updated: 2026-12-10
---

# Design — BUG-AICTX-TARGET

## Scope

Agent-rules tooling only:

- `tools/validate-ai-context.sh` — unchanged in RED; GREEN wires scope
  selection.
- `tools/lib/validate-ai-context-scope.sh` — new library (GREEN) that resolves
  the `--snapshot` target (ID, basename, or path; ambiguous IDs rejected) to
  the snapshot set: the target, every snapshot of its `capability_id`, its
  `supersedes`/`superseded_by` chain, and the index/README links that cover
  them.
- `tools/tests/validate-ai-context.test.sh` — existing suite extended with
  TEST-AICTX-TARGET cases (this RED).
- `common/workflows/common-sdd-context-snapshot-gate.workflow.md` — tool doc
  contract update (GREEN).

## Decisions

- Scoping filters which snapshots enter the audit; it never weakens the
  checks applied to the selected set. The unscoped path is byte-for-byte the
  current strict audit.
- Ambiguous snapshot IDs, second current snapshots for one capability,
  broken selected-snapshot links, and missing reciprocal supersession remain
  rejections inside the scoped set.
- The lowest test level is the focused shell CLI contract at the Boundary:
  `mktemp` fixtures invoke the real validator via `--root`/`--snapshot`.
- Application, Domain, HTTP, runtime, and credentials are `not_affected`;
  `canonical_scope: not_affected` for product.

## Test Gates

- Boundary RED/GREEN: `bash tools/tests/validate-ai-context.test.sh`
  (TEST-AICTX-TARGET-* inside the existing suite).
- Existing suite assertions (empty root, missing snapshot, baseline
  global/target green, placeholder negative) are preserved unchanged.
