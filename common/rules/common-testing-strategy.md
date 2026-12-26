---
rule_id: RULE-COMMON_TESTING_STRATEGY
trigger: model_decision
description: "Domain unit coverage and risk-based integration/E2E process plans without percentage-driven duplication."
---

# Testing Strategy And Coverage Ownership

This rule owns coverage scope and process-test planning. The risk matrix selects
applicable gates; test-first, isolation and assertion rules still own execution.

## Domain coverage: unit-only evidence

- Maintain at least **90%** statement/line coverage of production **Domain** code
  from **unit tests**. Identify actual Domain packages/classes from the architecture.
- Do not merge integration or E2E counters into the Domain unit numerator.
  Their execution cannot compensate for missing Domain unit evidence.
- Record tool, native command, production denominator, exclusions, baseline/current
  Domain percentage and uncovered invariants in the existing change artifact.
- No arbitrary exclusion, getters-only padding or changing a test expectation to
  pass a number. Test business invariants and meaningful accepted/rejected paths.
- Application unit tests remain mandatory for affected use-case behavior, with
  hand-written outgoing-port doubles; no separate universal percentage is imposed.
- When no Domain behavior is affected, record `domain: not_affected` with evidence;
  do not invent Domain code, tests or a percentage for documentation/tooling/UI.
- Existing explicitly stricter product checks remain visible until deliberately
  migrated; never silently change consumer CI or claim a pinned old policy changed.

## Integration and E2E: a coherent process plan

**No numeric coverage threshold** is imposed on integration, E2E or their merged
project report. These suites prove selected critical processes, success cases and
important edge/failure cases. Percentages may be diagnostic, never their acceptance
criterion. This changes the threshold, not whether an applicable test must pass.

Before their implementation, record one compact scenario matrix in the existing
tasks/design artifact. Each row identifies:

- process, actor, risk and requirement/scenario ID;
- real boundary, participating components and trust boundaries;
- successful outcome and selected important edge or failure cases;
- observable oracle: user result, persisted state, event or denied side effect;
- isolated fixture/dependencies, setup/readiness, cleanup and sensitive-data handling;
- executable test/command, owner, environment, timeout/retry policy and result.

Use the [process-plan fragment](../templates/process-test-plan.md) inside that
artifact when useful; it creates no additional mandatory document.

Choose edge cases by business impact and changed behavior: empty/boundary values,
invalid input, denied authorization, tenant crossing, duplicate delivery,
cancellation, timeout, failed dependency or partial recovery where relevant.
Do not repeat every Domain permutation at higher levels. Explain a category that
is not applicable instead of creating placeholder tests or exhaustive matrices.

## Distinct responsibilities

- Unit: pure Domain invariants and Application decisions; no real infrastructure.
- Integration: real Application/resource wiring and affected public contracts.
  Keep owned resources real; simulate only third-party APIs as existing rules allow.
- E2E: critical actor-visible journeys through the real composed system, including
  success and the important trust/recovery edge cases selected by risk.
- E2E remains required for critical/L3 scope under its existing gate. This policy
  creates no new runtime suite and preserves the named approved frontend route.

## Completion

Required Domain unit coverage passes; every selected critical process has executable
evidence, including its success and relevant important edges; missing journeys,
failed tests, flakes and unavailable environments stay explicit blockers.
Use the closest owning test level; manual QA is supplemental. Never weaken tests,
authority or scope to make a process green. Preserve TDD RED/GREEN/BLUE and approvals.
