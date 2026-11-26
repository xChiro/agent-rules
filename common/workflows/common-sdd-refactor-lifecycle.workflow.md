---
workflow_id: WORKFLOW-COMMON_SDD_REFACTOR_LIFECYCLE_WORKFLOW
trigger: manual
description: "Risk-scaled behavior-preserving lifecycle for production, tests, boundaries, and supporting artifacts."
---

# Common SDD Refactor Lifecycle Workflow

Use this workflow only when observable behavior remains unchanged. If behavior or a public contract changes, use the normal delta lifecycle.

Apply the behavior-preserving path in `RULE-COMMON_TEST_FIRST_DEVELOPMENT`: protection is GREEN before structural edits, and this workflow performs BLUE on production and test code. Observable behavior changes require a normal RED cycle.

## Phase 1: Anchor And Approve

- Identify the canonical capability and existing behavior protection.
- Classify risk. L0 documentation/config refactors create no SDD folder; executable L1 refactors use one compact `change.md` with `canonical_scope: not_affected`; L2/L3 use their normal profiles only when boundary/risk complexity requires them.
- State the design problem, structural outcome, affected actor/boundary, non-goals, files, protection tests, commands, and documentation impact.
- Default to sequential execution. Create routing, parallel, or handoff files only when their triggers apply.
- Obtain one human approval of the complete refactor, test protection and verification plan before active-change writes or characterization tests.

## Phase 2: Protect Existing Behavior

- Use existing GREEN unit/component/integration evidence or add the smallest characterization test.
- Show why RED is not applicable when the test protects already-current behavior.
- Pass the scoped technical Gate 3 check before editing production structure.
- Never weaken assertions or change expected public behavior to simplify the refactor.

## Phase 3: BLUE Incrementally

- Make one structural change at a time and rerun the narrowest protection test.
- Preserve actor ownership, Clean Architecture dependency direction, CQRS, provider-neutral inner layers, and all five SOLID principles.
- Refactor production and tests together where needed; keep helpers/doubles deterministic and test architecture isolated.
- Model meaningful domain concepts/invariants as Value Objects; do not introduce ceremonial wrappers.
- Keep every maintained source, test, configuration, CI, and script file `< 150` physical lines; exactly 150 fails.
- Use a named behavior-preserving Fowler refactoring when it describes the change.
- Stop and return to the delta workflow if observable behavior, contract, security meaning, data semantics, or business ownership changes.
- Update the selected profile's existing evidence; do not create universal verification/routing/history files.

## Phase 4: Verify And Converge

- Run affected unit/component and integration scopes plus build, format, lint, architecture, coverage, complexity, mutation, and documentation checks selected by risk.
- Record commands, results, exceptions, residual risk, and confirmation that canonical behavior is unchanged.
- Invoke `WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`, then `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW` after approval. With `canonical_scope: not_affected`, archival records the refactor without changing capability behavior.
- Invoke the context snapshot workflow only for `context_scope: existing | initialize`.

## Done

- Protection existed before production refactoring and the scoped technical Gate 3 passed.
- Observable behavior and public contracts remain unchanged.
- Architecture/ownership improved or the stated smell was removed.
- Mandatory BLUE covered production and test code, recorded the Value Object decision, and kept every maintained file `< 150` physical lines.
- Evidence matches the risk profile and conditional artifacts exist only when used.
- The change is archived once and no active duplicate remains.
