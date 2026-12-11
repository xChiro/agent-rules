# Validator Results — ai-context-target-validation

Exact command transcripts moved out of `tasks.md` to keep it under 150
physical lines. Each entry records the executed command, real output, and
exit status; gate verdicts and outcomes remain summarized in `tasks.md`.

## RED — TEST-AICTX-TARGET (2026-12-10, base fd8f034f8ca990a155107697bcc715963ad2ad72)

Executed with `tools/validate-ai-context.sh` unchanged:

```text
$ bash tools/tests/validate-ai-context.test.sh
FAIL: .../specs/context/ai-snapshots/unrelated.md is missing snapshot_title
FAIL: .../unrelated.md is missing artifact_id
FAIL: .../unrelated.md is missing artifact_title
FAIL: .../unrelated.md is missing capability_id
FAIL: .../unrelated.md is missing capability_title
FAIL: .../unrelated.md is missing spec_path
FAIL: .../unrelated.md is missing archived_change_path
FAIL: .../unrelated.md is missing captured_at
FAIL: .../unrelated.md is missing source_revision
FAIL: .../unrelated.md is missing supersedes
FAIL: .../unrelated.md is missing superseded_by
FAIL: .../unrelated.md has non-final status verified
FAIL: .../unrelated.md captured_at is not YYYY-MM-DD:
FAIL: .../unrelated.md spec_path does not resolve:
FAIL: SNAP-20260701-001 has no reciprocal valid supersedes link to
FAIL: SNAP-20260701-001 has no reciprocal valid superseded_by link to
FAIL TEST-AICTX-TARGET-01: scoped validation rejected a clean target
TEST-AICTX-TARGET suite exit=1
```

## GREEN/BLUE — TEST-AICTX-TARGET (2026-12-10)

```text
$ bash tools/tests/validate-ai-context.test.sh
PASS: AI context validator supports stable canonical specs and archived changes
TEST_EXIT=0

$ bash tools/tests/validate-sdd-change.test.sh
(all 13 cases PASS)
SDD_TEST_EXIT=0

$ bash tools/validate-agent-catalog.sh
PASS: agent catalog metadata, IDs, links, loading budget, and shared thresholds
CATALOG_EXIT=0

$ bash tools/validate-sdd-change.sh --base origin/main --head HEAD
SDD validation: risk=L1 files=8
PASS: SDD structural evidence for risk L1
SDD_EXIT=0

$ bash -n tools/validate-ai-context.sh && bash -n tools/lib/validate-ai-context-scope.sh && bash -n tools/tests/validate-ai-context.test.sh
SYNTAX OK

$ git diff --check
DIFF CHECK OK
```

BLUE physical line counts (all <150):

```text
     134 tools/validate-ai-context.sh
     123 tools/lib/validate-ai-context-scope.sh
     127 tools/tests/validate-ai-context.test.sh
      82 common/workflows/common-sdd-context-snapshot-gate.workflow.md
```

Notes: `tools/validate-ai-context.sh` was 151 lines before this change; the
scoped-selection wiring plus moving the document-link loop into
`check_context_document_links()` brought it under the limit. The agent-rules
SDD validator enumerates `git status --porcelain`, which collapses untracked
directories; the new evidence files were staged with `git add` (no commit) so
the change package is visible to it. No VO/domain/HTTP/runtime or credential
surface touched; scope is agent-rules tooling only.

## Scoped rework RED — TEST-AICTX-TARGET-07 swapped index rows (2026-12-10)

Review finding: the scoped index-row check `grep -Fq` on the `./<base>` link
target searched the whole index, so a swapped row (target basename linked
from another snapshot's row) passed. New assertion TEST-AICTX-TARGET-07 swaps
the `./example.md` and `./unrelated.md` link targets while preserving every
link target, then requires scoped rejection with `own index row` /
`index row.*snapshot`.

```text
$ bash tools/tests/validate-ai-context.test.sh
PASS: final AI context snapshot gate for specs/context/ai-snapshots/example.md
FAIL TEST-AICTX-TARGET-07: scoped validation accepted invalid evidence
RED_EXIT=1
```

(The dumped `PASS:` line is the validator output captured by `check_scoped`
before the assertion failure.)

## Scoped rework GREEN — TEST-AICTX-TARGET-07 (2026-12-10)

```text
$ bash tools/tests/validate-ai-context.test.sh
PASS: AI context validator supports stable canonical specs and archived changes
GREEN_EXIT=0

$ bash <validator> --root <disposable-066-fixture> --snapshot specs/context/ai-snapshots/2026-12-10-066-mission-reward-chance-snapshot.md
PASS: final AI context snapshot gate for specs/context/ai-snapshots/2026-12-10-066-mission-reward-chance-snapshot.md
SCOPED_EXIT=0

$ git diff --check && git diff --cached --check
DIFF CHECKS OK
```

GREEN change: `check_context_document_links` now anchors the row-link
requirement with `awk -F '|' -v id="$sid" '$1 == "" && $2 == " " id " "
{print}'` piped to `grep -F --` on the `./<base>` link target (exact
first-column row must contain the snapshot link), failing with `must be
linked from its own index row`; workflow doc gained the selected-snapshot
link-check sentence. Same-capability/bidirectional closure and global mode
unchanged. Line counts: validator 134, scope lib 124, test 137, workflow doc
82 — all <150.

## RED — TEST-AICTX-ARCHIVE (2026-12-10, validator unchanged)

`tools/tests/validate-sdd-change.test.sh` sources
`tools/tests/lib/validate-sdd-archive-compact-cases.sh` and runs
`test_archived_compact_change` (cases -01..-06) against the unchanged
`tools/validate-sdd-change.sh`:

```text
$ bash tools/tests/validate-sdd-change.test.sh
PASS: L0 needs no SDD folder
PASS: legacy feature specs are read-only before migration
PASS: L1 accepts one compact change file
PASS: active change folders reject lifecycle suffixes
PASS: L1 rejects production without compact change
PASS: L2 accepts standard four-file profile without routing or traceability file
PASS: rejects Domain before affected Application RED
PASS: rejects affected Application without its RED task
PASS: rejects Domain work after outer production starts
PASS: accepts Domain-only work with unaffected Application
PASS: accepts Application-only work without invented Domain tasks
PASS: L2 rejects missing delta
PASS: L3 accepts governed evidence profile
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-01 accepts archived compact L1 evidence
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-02 rejects missing validation_status
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-03 rejects mismatched archive_path
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-04 rejects active duplicate
PASS: TEST-AICTX-ARCHIVE-05 rejects missing changed test
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-06 rejects absent archive manifest
TEST_EXIT=1
```

Assertion-level RED as designed: all 13 pre-existing cases pass; the valid
archived package (-01) is rejected with the L1 active-required diagnostic;
-02/-03/-04/-06 fail for missing new diagnostics; -05 passes already because
it guards the pre-existing missing-test check. Suite exit 1.

## GREEN — TEST-AICTX-ARCHIVE (2026-12-10)

```text
$ bash tools/tests/validate-sdd-change.test.sh
PASS: L0 needs no SDD folder
PASS: legacy feature specs are read-only before migration
PASS: L1 accepts one compact change file
PASS: active change folders reject lifecycle suffixes
PASS: L1 rejects production without compact change
PASS: L2 accepts standard four-file profile without routing or traceability file
PASS: rejects Domain before affected Application RED
PASS: rejects affected Application without its RED task
PASS: rejects Domain work after outer production starts
PASS: accepts Domain-only work with unaffected Application
PASS: accepts Application-only work without invented Domain tasks
PASS: L2 rejects missing delta
PASS: L3 accepts governed evidence profile
PASS: TEST-AICTX-ARCHIVE-01 accepts archived compact L1 evidence
PASS: TEST-AICTX-ARCHIVE-02 rejects missing validation_status
PASS: TEST-AICTX-ARCHIVE-03 rejects mismatched archive_path
PASS: TEST-AICTX-ARCHIVE-04 rejects active duplicate
PASS: TEST-AICTX-ARCHIVE-05 rejects missing changed test
PASS: TEST-AICTX-ARCHIVE-06 rejects absent archive manifest
TEST_EXIT=0

$ bash tools/tests/validate-ai-context.test.sh
PASS: AI context validator supports stable canonical specs and archived changes

$ bash tools/validate-agent-catalog.sh
PASS: agent catalog metadata, IDs, links, loading budget, and shared thresholds

$ bash -n tools/validate-sdd-change.sh && bash -n tools/lib/validate-sdd-archive-compact.sh && bash -n tools/tests/lib/validate-sdd-archive-compact-cases.sh
SYNTAX OK

$ git diff --check && git diff --cached --check
DIFF CHECKS OK
```

GREEN change: `tools/validate-sdd-change.sh` sources
`tools/lib/validate-sdd-archive-compact.sh` only inside the L1 production
block; `check_compact_archives` validates each changed
`specs/changes/archive/<yyyy>/<change>/change.md` absent from the comparison
base via `validate_compact_archive` (nonempty manifest, change_id ==
basename, status archived, risk L1, archive_path == parent dir, no active
directory/file/symlink duplicate, canonical_action and canonical_scope both
`not_affected`, validation_status passed, verified_at YYYY-MM-DD, nonempty
source_revision); the L1 gate now requires `has_change` or
`compact_archive_evidence`. Deviation: the fail diagnostic keeps the
pre-existing literal `L1 production change has no compact
specs/changes/active/<change>/change.md` (required by
`tools/validate-agent-catalog.sh`'s fixed-string profile check, which is
outside the approved file scope) and appends `or valid archived package`.

## Self-validation and simulated self-archive (2026-12-10)

Self-validation used the complete changed manifest — union of
`git diff HEAD --name-only` and `git ls-files --others --exclude-standard`
(13 paths, no `git add`):

```text
$ bash tools/validate-sdd-change.sh --files <union-manifest>
SDD validation: risk=L1 files=13
PASS: SDD structural evidence for risk L1
SELF_EXIT=0
```

Simulated self-archive in a disposable `mktemp` project (fixture preserved):
the change folder was copied to
`specs/changes/archive/2026/ai-context-target-validation/` (no active
directory), only the disposable manifest was updated (`status: archived`,
`archive_path`, `validation_status: passed`, `verified_at: 2026-12-10`,
`source_revision: simulated-self-archive-fixture`, `canonical_path:
not_applicable` retained), all 13 real changed files were copied for
fidelity, and the manifest listed archive-substituted paths:

```text
$ bash tools/validate-sdd-change.sh --root <fixture> --files <fixture>/changed-files.txt
SDD validation: risk=L1 files=13
PASS: SDD structural evidence for risk L1
SELFARCHIVE_EXIT=0
```

Fixture: `/var/folders/qg/7d9b7ry90fs0c7sh6fkkwws80000gn/T/aictx-selfarchive.xVnQ82`

## RED — TEST-AICTX-ARCHIVE --files nuance (2026-12-10, reviewer-reproduced)

Reviewer finding: with an explicit `--files` list and no `--base`, a listed
archive manifest already present at HEAD was skipped by the
`git cat-file -e "${base_ref:-HEAD}:$file"` historic check, so caller-provided
diffs could not validate newly archived evidence; symlinked manifests were
also read through. New cases -07/-08/-09 added; -04 cleanup switched to
`rm` + `rmdir`.

```text
$ bash tools/tests/validate-sdd-change.test.sh
PASS: L0 needs no SDD folder
PASS: legacy feature specs are read-only before migration
PASS: L1 accepts one compact change file
PASS: active change folders reject lifecycle suffixes
PASS: L1 rejects production without compact change
PASS: L2 accepts standard four-file profile without routing or traceability file
PASS: rejects Domain before affected Application RED
PASS: rejects affected Application without its RED task
PASS: rejects Domain work after outer production starts
PASS: accepts Domain-only work with unaffected Application
PASS: accepts Application-only work without invented Domain tasks
PASS: L2 rejects missing delta
PASS: L3 accepts governed evidence profile
PASS: TEST-AICTX-ARCHIVE-01 accepts archived compact L1 evidence
PASS: TEST-AICTX-ARCHIVE-02 rejects missing validation_status
PASS: TEST-AICTX-ARCHIVE-03 rejects mismatched archive_path
PASS: TEST-AICTX-ARCHIVE-04 rejects active duplicate
PASS: TEST-AICTX-ARCHIVE-05 rejects missing changed test
PASS: TEST-AICTX-ARCHIVE-06 rejects absent archive manifest
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md or valid archived package
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-07 accepts listed manifest without --base
PASS: TEST-AICTX-ARCHIVE-08 rejects historic manifest with --base HEAD
SDD validation: risk=L1 files=3
FAIL: L1 production change has no compact specs/changes/active/<change>/change.md or valid archived package
Review the risk classification or add the missing spec/test/evidence artifacts before merging.
FAIL: TEST-AICTX-ARCHIVE-09 rejects symlink manifest
TEST_EXIT=1
```

Assertion-level RED as designed: -07 reproduces the skipped-candidate bug,
-09 reproduces the symlink read-through, -08 passes already as the
historic-evidence guard. Corpus-tamper disposition (review note): skipping
manifests already present at the comparison base is intentional — those
files never counted as new evidence and existing archive-corpus auditing is
outside the approved scope (same decision as 067); no new
auth/credentials/publication surface.

## GREEN — TEST-AICTX-ARCHIVE --files nuance (2026-12-10)

```text
$ bash tools/tests/validate-sdd-change.test.sh
PASS: L0 needs no SDD folder
PASS: legacy feature specs are read-only before migration
PASS: L1 accepts one compact change file
PASS: active change folders reject lifecycle suffixes
PASS: L1 rejects production without compact change
PASS: L2 accepts standard four-file profile without routing or traceability file
PASS: rejects Domain before affected Application RED
PASS: rejects affected Application without its RED task
PASS: rejects Domain work after outer production starts
PASS: accepts Domain-only work with unaffected Application
PASS: accepts Application-only work without invented Domain tasks
PASS: L2 rejects missing delta
PASS: L3 accepts governed evidence profile
PASS: TEST-AICTX-ARCHIVE-01 accepts archived compact L1 evidence
PASS: TEST-AICTX-ARCHIVE-02 rejects missing validation_status
PASS: TEST-AICTX-ARCHIVE-03 rejects mismatched archive_path
PASS: TEST-AICTX-ARCHIVE-04 rejects active duplicate
PASS: TEST-AICTX-ARCHIVE-05 rejects missing changed test
PASS: TEST-AICTX-ARCHIVE-06 rejects absent archive manifest
PASS: TEST-AICTX-ARCHIVE-07 accepts listed manifest without --base
PASS: TEST-AICTX-ARCHIVE-08 rejects historic manifest with --base HEAD
PASS: TEST-AICTX-ARCHIVE-09 rejects symlink manifest
TEST_EXIT=0

$ bash tools/validate-agent-catalog.sh
PASS: agent catalog metadata, IDs, links, loading budget, and shared thresholds

$ bash -n tools/lib/validate-sdd-archive-compact.sh && git diff --check && git diff --cached --check
SYNTAX OK / DIFF CHECKS OK

$ bash tools/validate-sdd-change.sh --root /var/folders/qg/7d9b7ry90fs0c7sh6fkkwws80000gn/T/aictx-selfarchive.xVnQ82 --files /var/folders/qg/7d9b7ry90fs0c7sh6fkkwws80000gn/T/aictx-selfarchive.xVnQ82/changed-files.txt
SDD validation: risk=L1 files=13
PASS: SDD structural evidence for risk L1
FIXTURE_EXIT=0
```

GREEN change (lib only, per mapped fix): `check_compact_archives` now skips
the base-existence check only when an explicit `--files` list is combined
with no `--base` (`[[ -z "$changed_file_list" || -n "$base_ref" ]] && git
cat-file -e ...`), so caller-provided diffs validate listed manifests while
historic archives still do not count when a base exists;
`validate_compact_archive` rejects `-L` manifests and symlinked directory
components (`cd -P`/`pwd -P` physical comparison) with `must not use a
symlink` before any read. Test helper gained `shift 4`/`"$@"` passthrough
for `--base`; -04 cleanup uses `rm` + `rmdir`.
