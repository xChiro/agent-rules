---
workflow_id: WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW
trigger: manual
description: "Implement a static or lightweight web frontend change without React-specific assumptions."
---

# Web Implement Frontend Change Workflow

## SDD Baseline

This workflow specializes `WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW` and applies `RULE-COMMON_TEST_FIRST_DEVELOPMENT`; the parent owns the single plan approval and technical Gate 3, the final evidence review, spec artifacts, routing, documentation, clean-up, security, coverage, and convergence. After the single plan approval, create the smallest correctly classified BDD-linked UI RED, apply the common test rules, pass technical Gate 3 before production behavior, implement the minimum GREEN, and complete mandatory BLUE for production and tests while evidence stays green. An automation gap pauses production behavior work; it is not an exception. Do not duplicate or reorder the parent lifecycle here.


Use this workflow for HTML, CSS, JavaScript, or TypeScript frontend changes in projects that are not React apps.

## 1. Understand The Page

- Identify the user-visible behavior or content change.
- Locate or create the owning User Story based spec.
- Confirm the BDD Given/When/Then acceptance scenario and verification status.
- When parallel execution is declared, check `parallel-tracks.md` before editing files.
- Identify whether the change affects layout, navigation, forms, assets, API calls, or deployment.
- Inspect the existing HTML/CSS/script organization before editing.
- Preserve the current visual language unless the task asks for a redesign.
- Classify each behavior partition before implementation: `unit` for pure script logic, `component` for DOM interaction/accessibility/layout state in the available frontend harness, or `integration` for a real browser/network boundary. Record its `TEST-*`, path, standalone command, expected RED reason, and mapped production files.

## 2. RED

- Write and run the smallest executable test at the selected level.
- Confirm the test fails for the intended missing behavior while the mapped HTML, CSS, JavaScript, or TypeScript production files remain unchanged.
- Obtain the applicable Gate 3 before editing those production files.
- Treat browser/manual/visual QA as supplemental only. Build, lint, screenshots without executable assertions, or an automation-gap note do not unlock production code.
- When no suitable harness exists, add only the minimum behavior-free test harness first, record those harness files, and then produce RED.

## 3. GREEN Then BLUE

- Change the smallest set of files that owns the behavior.
- Keep semantic HTML and accessible labels.
- Keep CSS responsive with explicit constraints.
- Keep scripts small and event-driven.
- Do not add backend-style layers, ports, or use cases to static frontend work.
- Edit only production files mapped to the approved RED. A newly discovered responsibility starts a new test-first cycle before its production edit.
- Make the focused test GREEN, then complete BLUE in small steps while it remains green. Refactor HTML/CSS/script production and test code, preserve the project's frontend architecture, remove duplication and hidden test policy, and keep every changed maintained source/test/configuration/CI/script file `< 150` physical lines. Do not force backend-style Clean Architecture or ceremonial Value Objects into a lightweight frontend.

## 4. Validate

- Check mobile and desktop layout when visual behavior changed.
- Run the project build or static check if one exists.
- Verify links, forms, assets, and API calls touched by the change.
- Make sure no secrets or environment-only values were committed into frontend code.
- Confirm every changed production file maps to its preceding RED, test type, scoped Gate 3 technical result, and GREEN command.
