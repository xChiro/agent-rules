---
change_id: CHG-0009-phase-rule-packs
change_title: Reduce repeated rule context and scope coverage to Domain unit tests
status: archived
risk: L1
risk_level: L1
canonical_scope: not_affected
canonical_paths: []
archive_path: specs/changes/archive/2026/CHG-0009-phase-rule-packs
validation_status: passed
verified_at: 2026-12-26
source_revision: e26750da0328268eba47ccefbfa03b6200970ab5
canonical_action: not_affected
change_action: compact_change
execution_mode: sequential
primary_workflow: WORKFLOW-COMMON_SDD_IMPLEMENT_CHANGE_WORKFLOW
created: 2026-12-25
context_scope: none
---

# Phase-scoped instructions and coherent testing policy

Approval A: owner said "aplica las sugerencias" and explicitly requires 90%
Domain production coverage from unit tests, with integration/E2E driven by
critical processes, success cases and important edges rather than a 90% target.
The prior review supplies the plan: normative owners, per-phase packs, concise
tool results and coherent compact artifacts, preserving the user's design style.

Most edits are L0 catalog/instruction maintenance. A compact L1 profile covers
the new local text-pack utility; it reads selected catalog files only and never
starts an agent, grants authority, spends model budget or modifies consumer repos.
No product capability spec is created for a catalog maintenance tool.

## Scope and tests

- T-001: testing-policy contract test RED before replacing the global-coverage
  instruction; update common/rules, workflows, language specializations and routes.
- T-002: phase-pack CLI test RED before tools/context implementation; prove
  correct phase/language/risk selection, deduplication, stable output, missing/unknown
  sources rejected without partial output, and prevention of outside-root reads.
- T-003: shorten duplicated SDD/Go instructions without removing their unique
  constraints. Keep sources authoritative and phase references explicit.
- T-004: regenerate Devin adapters, run native catalog/adapter tests and verify
  the already installed global links. Existing unrelated skill installations stay intact.
- T-005: measure source/pack sizes and validate links/syntax/diff. Report file-size
  reduction separately from actual token cost; no paid trial is authorized.

Commands: python3 -B tools/tests/testing-policy.test.py;
python3 -B tools/tests/phase-packs.test.py;
python3 -B tools/tests/devin-skills.test.py;
bash tools/tests/validate-agent-catalog.test.sh;
python3 tools/devin/generate-skills.py --check; git diff --check.
For this tooling-only slice there is no Domain production code: no artificial
90% coverage report. Unit/integration/E2E requirements remain on consumer behavior.

## Compatibility and rollback

Devin global symlinks keep using the same checkout; no provider/hook changes.
Keep frozen catalog checkouts and reviewed consumer pins unchanged. They need an
explicit reviewed upgrade before reporting the new policy as pinned enforcement.
No automatic editing of consumer CI, archived evidence or another session's work.
Rollback reverts only this owned diff; do not reset the checkout or other worktrees.
Final review/commit/push are separate from this local implementation.

## Evidence

T-001 complete: initial policy tests failed for the absent policy source and old
project-wide workflow; current policy tests pass (3). Gate 3 for this catalog
contract passed after classifying those expected failures. No consumer production
code or coverage counters were changed.

T-002 complete: the initial CLI invocation failed because the planned executable
was absent, authorizing only the local renderer. The original fixture-copy error
was test setup, not behavior RED. Current CLI regression tests pass (9), including
full-body and phase/boundary selection, deduplication, stable hashes, hash changes,
unknown/missing sources, duplicate IDs, metadata mismatch and symlink escape.

T-003 complete: constitution and Go architecture/use-case/quality sources now
route repeated obligations to owners; unique architecture/style constraints remain.
Live common/Go/C# coverage wording uses the new strategy. Archived policy is intact.

T-004 complete: Devin adapter tests pass (7); generator --check and installed
--check verify 49 skills and 5 agents. Native catalog validator passes; its
regression suite rejects the existing lifecycle/TDD/BLUE/CQRS/context/assertion
mutations. Disposable Windsurf installation test passes guide, focused links and
manifest. This is not a claim that the system-wide copied catalog was refreshed.

T-005 complete: git diff --check passes; JSON profiles parse; CLI runs using only
Python standard library. Seven matching sources changed from 13,161 to 7,267
words (44.78% less) and 99,848 to 55,056 bytes (44.86% less). This sample includes
unchanged shared owners; it is not total catalog size or actual token/cost savings.
Metrics and reproducible rendered examples:
`/Users/chiro/Reports/sdd-context-optimization-20261225/results.json`.

## Process verification for this slice

| Process / actor | Real boundary and level | Success / important edges / oracle | Fixture and execution |
| --- | --- | --- | --- |
| Agent requests current phase context | Integration: actual Python CLI plus TSV/JSON/Markdown files | Complete correct sources once, deterministic output; missing/unknown/tampered/escaping sources produce nonzero and empty stdout | Fresh temporary catalog including a path with spaces; 30-second subprocess timeout, no retries; automatic cleanup; phase-packs.test.py: 9 passed |
| Devin discovers current rules | Integration: real generator/installer and installed symlinks | Readable canonical links; idempotent installation; stale generation and collisions rejected without replacing unrelated files | Fresh temporary skills/catalog; standard-library fixtures; devin-skills.test.py: 7 passed; live installed --check passed |
| Copied editor catalog keeps phase guide | Integration: disposable installer/filesystem | Current guide, selected relative links and checksums match | Temporary Codeium/system homes, MCP skipped; windsurf-phase-loading.test.sh passed |

Domain: not_affected — this slice has no Domain production layer. Application
unit thresholds are not invented. Product/browser E2E: not_applicable — no deployed
service or product journey changes; the actual local CLI runs above cover the
executable tool entry point and satisfy its local execution check. No sensitive
fixtures, real credentials, paid requests, external APIs or runtime resources.
Tests use synchronous local subprocesses, no retry-based masking or shared state.
All selected checks passed; system/pinned-consumer rollout remains a separate
reviewed dependency, not a waived failure or a deployment result.

Security/BLUE review: relative paths and identities are validated, sources resolve
inside the catalog, and the whole pack is validated before stdout. No commands from
source files are executed. Changed renderer/helper/test files are below 150 lines;
no Domain value object or extra architecture layer is justified for text rendering.
The source map is an explicit starting selection, not permission to skip mandatory
references. Documentation updated in README, router, phase guide and utility guide.
Owner authorized the local commit on 2026-12-25: "haz los commits necesarios".
The owner subsequently approved consolidation, publication and main integration
on 2026-12-26: "ponlo en main para terminar todo". No capability spec is affected;
context_scope is none because this tooling change needs no separate snapshot.
The catalog archive is complete; runtime compatibility is a separate reviewed change.
