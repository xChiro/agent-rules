# Phase-Scoped Context Loading

This map selects sources, not new gates or exceptions. Read applicable sources
in full before dependent actions; defer future-phase procedures until needed.

From the real catalog checkout, use `python3 -B tools/context/build-phase-pack.py
--phase plan --language go --risk L2` (replace phase/language/risk). The
pack utility (`tools/context/README.md` in that checkout) emits complete sources,
stable hashes and no model calls. Add triggered boundaries and exact extra IDs;
the selection does not waive a missing applicable rule or replace project AGENTS.
This utility is shared by Devin Desktop and OpenHands without changing their runner.

## Start With The Current Work

Read applicable `AGENTS.md`, spec index/current change, and the latest relevant
checkpoint on resume. Verify checkout, ownership, pending work, and approvals.
Apply [risk classification](./rules/common-change-risk-classification.md): L0
uses native checks, no SDD folder. L1–L3 load [SDD discipline](./rules/common-sdd-agentic-discipline.md),
one primary workflow, its parent lifecycle, and one actual language baseline.

## Load Before The Dependent Action

| Phase or trigger | Canonical sources to add |
| --- | --- |
| Plan | [Spec](./workflows/common-sdd-spec.workflow.md), [structure](./rules/common-sdd-spec-structure.md), [BDD](./workflows/common-bdd-specification.workflow.md); affected-boundary design constraints. |
| First write/transfer | [Concurrent work](./rules/common-concurrent-feature-work.md); register even solo work. |
| Tests/implementation | [Test-first](./rules/common-test-first-development.md), [isolation](./rules/common-test-layer-isolation.md), [assertions](./rules/common-test-assertion-structure.md), backend [inside-out](./rules/common-inside-out-development.md), current work-type rules. |
| Scoped RED gate | [Evidence review](./workflows/common-sdd-review-test-evidence.workflow.md) before mapped GREEN. |
| Boundary | Actual HTTP, CLI, persistence, messaging, UI, or deployment rules. Persistence alone does not imply HTTP. |
| Verification/review | [Lifecycle](./workflows/common-sdd-change-lifecycle.workflow.md) verification and every applicable gate procedure. |
| Approved consolidation | [Archive](./workflows/common-sdd-consolidate-archive.workflow.md); snapshots only when triggered. |
| Checkpoint/resume | [Continuity](./rules/common-context-continuity.md) and [checkpoint](./workflows/common-sdd-context-checkpoint.workflow.md); preserve the 60% threshold. |

Load risk/security/architecture constraints before their design decisions.
Resolve IDs exactly; missing/conflicting sources block dependent work.
Follow references before their dependent actions; do not expand every reference
recursively into future-phase procedures. The pack is not a summary or approval.

## Reuse And Tool Output

- Reuse loaded paths/revisions while full requirements remain available;
  reload changed or lost sources after compaction. No manifest is required.
- Search symbols before reading code; finish truncated procedures in chunks.
- Keep complete logs reviewable; return concise results and reproducible failures.
- Store evidence [once](./rules/common-sdd-spec-structure.md#evidence-capture);
  rerun for changed inputs or required gates.
- Preserve stable cacheable prefixes and current decisions; cache hits are useful.

## Measure Before Claiming Savings

Compare input/cache/output tokens, calls, cost per accepted task, test outcomes,
review findings, and human repair. Missing metrics are unknown; shorter text
alone does not prove savings.
