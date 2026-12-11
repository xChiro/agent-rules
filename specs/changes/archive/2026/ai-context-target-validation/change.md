---
change_id: ai-context-target-validation
title: Scope selected AI context validation
status: archived
risk: L1
change_action: compact_change
canonical_action: not_affected
canonical_scope: not_affected
canonical_path: not_applicable
canonical_paths: []
archive_path: specs/changes/archive/2026/ai-context-target-validation
context_scope: none
validation_status: passed
reviewer: "Human (Devin Desktop user)"
verified_at: 2026-12-10
source_revision: reviewed-working-tree-diff-from-fd8f034f8ca990a155107697bcc715963ad2ad72
bug_id: BUG-AICTX-TARGET
regression_id: REG-AICTX-TARGET
created: 2026-12-10
updated: 2026-12-10
---

# BUG-AICTX-TARGET — Scope selected AI context validation

## Actual behavior

`tools/validate-ai-context.sh --snapshot <target>` still scans every snapshot
under `specs/context/ai-snapshots/` and applies the full audit to all of them;
the target only adds final-gate checks. Unrelated legacy snapshot debt
therefore fails a run that was asked to validate one selected snapshot. On the
HBK repository this surfaces as ~298 pre-existing FAIL lines against
`specs/context/ai-snapshots/` dated 2026-07/08, so no targeted validation can
pass until that debt is repaired.

## Expected behavior

Tool contract: "With --snapshot, validate the requested snapshot, its
capability and supersession chain, and the relevant links. Without
--snapshot, audit all snapshots strictly."

## Root cause

The snapshot scan loop applies every metadata, index, path, link, size, and
supersession check to every discovered file regardless of `--snapshot`; there
is no scope filter for the requested target, its capability set, or its
supersession chain.

## Delta

- ADDED: scoped validation mode — `--snapshot` limits the audit to the
  requested snapshot, the snapshots of its capability, its supersession
  chain, and the relevant index/README links; ambiguous IDs, broken selected
  links, and missing reciprocal supersession are still rejected.
- MODIFIED: `tools/validate-ai-context.sh` consults the new scope library;
  unscoped invocation keeps the strict all-snapshot audit unchanged.
- MODIFIED (TEST-AICTX-ARCHIVE): `tools/validate-sdd-change.sh` accepts a
  validated archived compact L1 `change.md` as evidence alongside the
  active compact change, so this change can consolidate without an active
  duplicate.
- ADDED (TEST-AICTX-ARCHIVE): `tools/lib/validate-sdd-archive-compact.sh`
  and `tools/tests/lib/validate-sdd-archive-compact-cases.sh`.
- REMOVED: nothing.

## Regression contract

`REG-AICTX-TARGET — Validate selected capability without unrelated snapshot
debt`: TEST-AICTX-TARGET proves a scoped run passes with unrelated legacy
debt present, the unscoped audit still fails naming that debt, and ambiguous
IDs, duplicate current snapshots, broken selected links, and missing
reciprocal supersession are each rejected with a diagnostic.

## Affected files

- `tools/validate-ai-context.sh`
- `tools/lib/validate-ai-context-scope.sh` (new, GREEN phase)
- `tools/tests/validate-ai-context.test.sh`
- `common/workflows/common-sdd-context-snapshot-gate.workflow.md`
  (documentation, GREEN phase)
- `tools/validate-sdd-change.sh` (TEST-AICTX-ARCHIVE)
- `tools/lib/validate-sdd-archive-compact.sh` (new, TEST-AICTX-ARCHIVE GREEN)
- `tools/tests/validate-sdd-change.test.sh` (TEST-AICTX-ARCHIVE)
- `tools/tests/lib/validate-sdd-archive-compact-cases.sh` (new,
  TEST-AICTX-ARCHIVE RED)
- `specs/changes/active/ai-context-target-validation/`

## Approval And Routing

- Approval: user approved the complete plan and mapped tests via `si` in the
  Devin session; registry session
  `devin-sidekick-ai-context-target-validation`, base
  `fd8f034f8ca990a155107697bcc715963ad2ad72`.
- Extension approval (2026-12-10): user approved partition
  `TEST-AICTX-ARCHIVE` extending this same L1 change — the agent-rules
  structural validator must accept newly archived compact L1 evidence
  without loosening requirements. Registry scope expanded atomically; no
  real consolidation is performed.
- Final approval (2026-12-10): user explicitly approved final
  consolidation/archive of this tooling change after the final review was
  presented; reviewer Human (Devin Desktop user);
  `validation_status: passed`.
- `source_revision` records the reviewed working-tree diff measured from
  base `fd8f034f8ca990a155107697bcc715963ad2ad72`; the base commit itself
  does not contain these edits.
- `context_scope: none` — agent-rules owns no project AI-context snapshot
  convention for this tooling change; the snapshot gate workflow was not
  invoked and no context artifacts were created.

## Archive Outcome (2026-12-10)

Post-archive verification, run in this worktree with the completed changed
manifest (union of `git diff HEAD --name-only --diff-filter=ACMR` and
`git ls-files --others --exclude-standard`, existing paths only, 15 entries):

```text
$ bash tools/validate-sdd-change.sh --base origin/main --head HEAD --files <manifest>
SDD validation: risk=L1 files=15
PASS: SDD structural evidence for risk L1

$ bash tools/validate-agent-catalog.sh
PASS: agent catalog metadata, IDs, links, loading budget, and shared thresholds

$ git diff --check && git diff --cached --check
(clean)
```

`specs/changes/active/` holds no copy of this change; the package exists
once under `specs/changes/archive/2026/ai-context-target-validation/`.
Git state note: the four previously staged active paths now show `AD`
(staged add, worktree-deleted by the move) and the archive package is
untracked — left unstaged per delivery rules; no `git add` performed.
- Route: agent-rules tooling only — `canonical_scope: not_affected` for
  product; Application, Domain, HTTP, runtime, and credentials are
  `not_affected`; the focused shell CLI contract at the Boundary is the
  lowest test level.
- Rollback: revert the whole change; the unscoped audit path is unchanged.
