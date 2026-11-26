---
workflow_id: WORKFLOW-COMMON_SDD_IMPLEMENT_CHANGE_WORKFLOW
trigger: manual
description: "Implement an SDD change in a runtime without a specialized catalog workflow, using the repository's real test and architecture conventions."
---

# Common SDD Implement Change Workflow

Use this as the **single implementation primary** only when the repository's runtime has no applicable language-specific primary in the catalog. The parent remains `WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW`; this workflow does not relax its plan approvals, risk profile, BDD meaning, RED/GREEN/BLUE order, technical Gate 3 checks, or final review. Read local `AGENTS.md`, package/build files, test commands, and architecture before selecting files or tools. Do not pretend to follow a language workflow for a different stack.

For each approved behavior partition:

1. Record the owning capability, observable BDD scenario, lowest correct test level, exact standalone command, expected RED reason, mapped production files, and affected boundary.
2. Add only the test and behavior-free harness needed for that partition. Run RED and reject failures from tooling, fixtures, syntax, or unrelated code.
3. Pass the scoped technical Gate 3 using `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` before editing mapped production behavior.
4. Implement the minimum GREEN in mapped files. Keep domain decisions separate from transport, persistence, UI, and provider details according to the project's architecture; use meaningful domain types and DDD modeling where business invariants require them.
5. Complete mandatory BLUE for production and tests while focused and affected-scope tests remain green. Run the quality, documentation, security, coverage, mutation, E2E, and integration checks selected by the common lifecycle and repository rules.

Record actual commands and results in the active change. If the runtime has no executable test harness, add the smallest behavior-free harness supported by the project before production changes, or report the blocker. Do not replace RED with a build, lint, manual QA, or an invented test. If the repository's conventions conflict with a canonical gate, surface the conflict in the plan instead of silently waiving the gate.
