# Global SDD Engineering Rules

Canonical: `~/.codeium/windsurf/common`. Specs: `specs/`.

## Required Lifecycle

- Start from a traceable User Story and abstract BDD scenario with business examples and observable outcomes.
- Route defects through `common-sdd-fix-bug.workflow.md`: reproduce, classify, preserve the contract, and record `BUG-*`/`REG-*`; never weaken acceptance to make a bug pass.
- Identify the canonical capability and create the L1–L3 active change before code. Renew plan approval only for material changes to behavior, scope, risk, trust boundary, or test strategy.
- Record routing inline; create `workflow-routing.md` only for ambiguous workflows or ownership.
- Give every SDD ID one concise title. Display `<ID> — <title>`; store `*_id`/`*_title` separately. Task/change titles start with an action verb.
- Before `specs/**` or RED, get one human approval for the complete plan and tests. After all technical checks pass, request one final review.
- Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT`: pass technical Gate 3 after classified RED and before mapped production. Manual QA/build/lint/typecheck never unlock production.
- Work one `T-* — <action and outcome>` microtask at a time; record outcome, verification, and next step.
- At 60% context, run `common-sdd-context-checkpoint.workflow.md`, update the active change, and request a new context.
- Follow `RULE-COMMON_INSIDE_OUT_DEVELOPMENT`: Application RED first → demanded Domain RED/GREEN/BLUE/gate → Application GREEN/BLUE/core gate → conditional Boundary RED/GREEN/BLUE. Use real Domain values and hand-written Application port doubles.
- Tests: fresh Mothers/builders in Arrange; one-line Act; assertions only in Assert. Go follows `RULE-GO_TEST_ASSERTIONS`: testing + Testify assert/require; require.NoError before dependent checks, no manual assertion branches.
- Invoke `common-sdd-review-test-evidence.workflow.md` after RED; record its decision before GREEN.
- After minimum GREEN, mandatory BLUE refactors production/tests while green: Clean Code/SOLID/Clean Architecture/CQRS, meaningful Value Objects, isolated tests, and `< 150` physical lines per maintained file (150 fails). New behavior returns to RED.
- Run `tools/validate-sdd-change.sh` in every PR and before final validation; record risk and result.
- Before STG/PR: apply the common local deployment gate.
- Run mutation for L2 non-trivial logic and all L3; all L3 run the critical-E2E gate. Only `hbk-web-app` without an E2E suite, backend change or new identity/auth/secret/API boundary may use approved frontend unit/component tests. Keep mutation, security, coverage and independent review; do not claim E2E execution or server authorization.
- Run documentation before final review. Snapshot after consolidation only for `context_scope: existing | initialize`.
- Run clean-up before final validation; apply Fowler refactorings and keep in-scope maintained source, tests, configuration, CI, and scripts below 150 physical lines.
- When selected by risk, run the security gate; record role, trust-boundary evidence, and no Critical/High findings.
- Run the coverage gate when selected by risk; applicable production scope requires `>= 90%` and no affected-scope regression.
- After gates converge, verify, consolidate the approved delta into `specs/capabilities/`, and archive it.
- Before writes, follow `common-concurrent-feature-work.md`; register scope/worktree/resources. Default to one agent.

## Architecture

- Preserve the repository's existing architecture and stricter local product constraints.
- Load `common-security-and-identity.md` for identity, OAuth/OIDC, auth, sessions, secrets, exposure, or CI credentials.
- Apply SOLID (SRP/OCP/LSP/ISP/DIP), Clean Architecture, CQRS, and YAGNI; no speculative abstractions.
- Keep domain/application independent from transport, persistence, frameworks, cloud SDKs, UI, logging, and deployment.
- Keep Domain/Application provider-neutral; technology names belong only in outer adapters/configuration.
- Backend ports/adapters: one CQRS command/query operation each; no repository-shaped grouping.
- Keep delivery, adapters, and composition thin; behavior stays in named use cases/domain policy.
- Open Application RED before demanded Domain cycles; complete Application before infrastructure, interface, composition/IaC. Outer tasks wait for `LAYER-GATE-APPLICATION`.

## Backend Tests

- Use exactly two folders/suites: `tests/unit/` and `tests/integration/`.
- Integration uses `tests/integration/http/` for public entry and `tests/integration/infrastructure/` for real adapters/resources.
- Use Docker/Testcontainers/faithful emulators for owned resources. Simulate third-party APIs with WireMock; keep application wiring real.
- Run every affected scope independently from clean state. Do not create a third runtime suite.
- Canonical CI jobs are `unit-tests` and `integration-tests`.

## Loading

- Use this file as bootstrap. Load one primary workflow, one language baseline, and only rules for the active phase/boundary; never load the whole catalog.
- Common mandatory rules are the floor. Local rules may be stricter; report equal-level conflicts.
- Resolve common IDs in `common/workflows/`; language IDs in `common/languages/<language>/workflows/`; then global/system assets. Use exact `.md`; never project `.windsurf/workflows/`.
- Load common SDD/context, active language, and focused boundary assets only when applicable; record routes.
- Use `go-sdd-implement-change` or `csharp-sdd-implement-change` for backend changes and the matching refactor workflow for behavior-preserving cleanup.
- Preserve `react-create-hbk-webapp-template` for HBK React foundations and use `hbk-identity-webapp` as reference.

## IDE And Agent Scope

- This global configuration is the source for Windsurf, Devin Desktop's fallback, and the GoLand, WebStorm, and Rider plugins.
- Devin cloud uses organization/repository Skills & Rules; this store serves Windsurf/Devin Desktop.
