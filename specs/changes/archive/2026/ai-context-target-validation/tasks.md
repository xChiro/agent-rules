---
change_id: ai-context-target-validation
artifact: tasks
status: archived
updated: 2026-12-10
---

# Tasks — BUG-AICTX-TARGET / TEST-AICTX-ARCHIVE

- T-01 — TEST-AICTX-TARGET boundary RED: extend
  `tools/tests/validate-ai-context.test.sh` so a scoped run passes with
  unrelated legacy debt present while the unscoped audit still fails naming
  it; negatives cover ambiguous ID, duplicate current snapshot, broken
  selected link, and missing reciprocal supersession. Status: completed —
  assertion RED recorded in `evidence/validator-results.md`.
- T-02 — Record RED evidence and stop for Gate 3 review before touching the
  validator. Status: completed — Gate 3-BOUNDARY passed.
- T-03 — GREEN: add `tools/lib/validate-ai-context-scope.sh`, wire scoped
  selection into `tools/validate-ai-context.sh`, and update the snapshot-gate
  workflow doc; rerun the suite. Status: completed.
- T-04 — BLUE/cleanup, suite rerun, `git diff --check`, evidence, and final
  review before consolidation. Status: completed — final review passed
  2026-12-10; archived.
- T-05 — TEST-AICTX-ARCHIVE boundary RED: extend
  `tools/tests/validate-sdd-change.test.sh` via sourced
  `tools/tests/lib/validate-sdd-archive-compact-cases.sh` (cases
  TEST-AICTX-ARCHIVE-01..06) while `tools/validate-sdd-change.sh` stays
  unchanged. Status: completed — assertion RED recorded in
  `evidence/validator-results.md`.
- T-06 — Record archive RED, pass scoped Gate 3-BOUNDARY, then GREEN: add
  `tools/lib/validate-sdd-archive-compact.sh` and wire the L1 evidence check.
  Status: completed — GREEN recorded in `evidence/validator-results.md`.
- T-07 — TEST-AICTX-ARCHIVE verification: focused suites, full-manifest
  self-validation, simulated self-archive fixture; evidence and final review.
  Status: completed — all checks exit 0 including the simulated post-archive
  state; final review passed 2026-12-10; archived.
- T-08 — Reviewer-reproduced `--files` nuance: cases -07/-08/-09 cover
  explicit-list semantics and symlink rejection. Status: completed — RED
  recorded, focused Gate 3 passed, GREEN lib-only fix verified; transcripts
  in `evidence/validator-results.md`.
- T-09 — Final tooling review and approved consolidation/archive. Status:
  completed — user explicitly approved final consolidation/archive
  (2026-12-10); package moved to `specs/changes/archive/2026/`; outcome
  recorded below.

## Gates

- Application: `not_affected` — agent-rules tooling only.
- Domain: `not_affected`.
- HTTP boundary: `not_affected` — no service endpoint changes.
- Runtime: `not_affected` — no service runtime changes; fixtures are
  `mktemp` shell trees only.
- Credentials/secrets: `not_affected`.
- `canonical_scope`: `not_affected` for product capabilities.
- Boundary (lowest test level): focused shell CLI contracts via
  `bash tools/tests/validate-ai-context.test.sh` and
  `bash tools/tests/validate-sdd-change.test.sh`.
- Gate 3-BOUNDARY (TEST-AICTX-TARGET): **passed** (2026-12-10) — lead reviewed
  the complete RED diff, isolated shell CLI fixtures, approved expectation,
  unchanged production validator, and assertion-level failure for
  TEST-AICTX-TARGET-01. GREEN mapping per `design.md`.
- Gate 3-BOUNDARY (TEST-AICTX-TARGET-07 rework): **passed** (2026-12-10) —
  scoped review of the swapped-index-row RED; GREEN anchors the row-link
  requirement to the snapshot's own first-column index row.
- Gate 3-BOUNDARY (TEST-AICTX-ARCHIVE): **passed** (2026-12-10) — assertion
  RED inspected: 13 pre-existing cases pass, TEST-AICTX-ARCHIVE-01 rejected
  by `L1 production change has no compact specs/changes/active/<change>/change.md`
  with the validator unchanged; -05 already green as an existing-behavior
  guard. Transcript: `evidence/validator-results.md`.

## Test IDs And Commands

- TEST-AICTX-TARGET — existing suite extension, fresh `mktemp` fixture roots,
  unchanged validator invoked as `bash "$validator" --root "$fixture"
  [--snapshot <target>]`:
  `bash tools/tests/validate-ai-context.test.sh`
- TEST-AICTX-ARCHIVE — `tools/tests/validate-sdd-change.test.sh` sources
  `tools/tests/lib/validate-sdd-archive-compact-cases.sh` and runs
  `test_archived_compact_change` (cases -01..-06) against unchanged
  `tools/validate-sdd-change.sh`:
  `bash tools/tests/validate-sdd-change.test.sh`

## RED Evidence — TEST-AICTX-TARGET

Assertion-level RED, suite exit 1: TEST-AICTX-TARGET-01 rejected because the
scoped run audited unrelated legacy debt. Exact transcript:
[evidence/validator-results.md](evidence/validator-results.md).

## GREEN/BLUE Evidence — TEST-AICTX-TARGET

All focused commands exit 0 (ai-context suite, sdd-change suite 13 cases,
catalog, self-validation risk L1, `bash -n`, `git diff --check`); BLUE line
counts all <150. Transcript, notes, and counts:
[evidence/validator-results.md](evidence/validator-results.md).

## Scoped rework — TEST-AICTX-TARGET-07 swapped index rows

Review finding: the scoped index-row check searched the whole index, so a
swapped row passed. RED exit 1 (accepted invalid evidence); scoped
Gate 3-BOUNDARY passed; GREEN exit 0. Transcript:
[evidence/validator-results.md](evidence/validator-results.md).

Retained dispositions: the final target gate demands the snapshot's own
index row and resolves relative links inside the selected snapshots, while
the unscoped legacy audit is unchanged and the shared context README stays
in scope even with `--snapshot`; the selected own-row canonical form
requires the exact `./` link target — `name.md` without `./` and
`./name.md#anchor` are unsupported by design. TEST-AICTX-TARGET-05 asserts
`own index row` rather than `must be linked exactly once` because the
retargeted link still occurs exactly once, so the count diagnostic would be
misleading.

## TEST-AICTX-ARCHIVE — approved extension (2026-12-10)

The out-of-scope self-archive blocker discovered above is now fixed inside
this same L1 change: user approved partition `TEST-AICTX-ARCHIVE` so
`tools/validate-sdd-change.sh` accepts a validated archived compact L1
`change.md` (`specs/changes/archive/<yyyy>/<change>/change.md`) alongside
the active compact change, without loosening active requirements. Registry
scope was expanded atomically to `tools/validate-sdd-change.sh`,
`tools/lib/validate-sdd-archive-compact.sh`,
`tools/tests/validate-sdd-change.test.sh`, and
`tools/tests/lib/validate-sdd-archive-compact-cases.sh`. No real
consolidation is performed; a simulated self-archive fixture proves the
post-archive state passes.

## GREEN/Verification Evidence — TEST-AICTX-ARCHIVE

All 19 assertions in `tools/tests/validate-sdd-change.test.sh` pass; the
ai-context suite, agent catalog, `bash -n` on all three touched scripts, and
both diff checks are clean. Self-validation on the complete 13-path changed
manifest passes risk L1, and the simulated self-archive fixture
(`specs/changes/archive/2026/ai-context-target-validation/`, no active
directory) also passes risk L1. Exact transcripts:
[evidence/validator-results.md](evidence/validator-results.md). One
deviation: the L1 fail diagnostic retains the pre-existing literal required
by `tools/validate-agent-catalog.sh` and appends `or valid archived
package`.

## Context Checkpoint

Paused at
[CHECKPOINT-20261210-164908](handoffs/context-checkpoints/CHECKPOINT-20261210-164908.md)
(2026-12-10, manual conservative trigger — no measured percentage claimed):
T-07 tooling archive verification complete; next T-08 final tooling review
and approved consolidations. Final review and explicit consolidation
approval are still required — the latest user `approved` predates final
evidence.
