---
workflow_id: WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW
trigger: manual
description: "Converge affected project and canonical documentation at the selected SDD risk profile."
---

# Common SDD Update Documentation Workflow

Use this workflow for the documentation task recorded in an L1–L3 active change. It does not require a routing file and does not own final AI snapshots.

## Preconditions

- The active change identifies this workflow inline or in conditionally required routing.
- Behavior/structure is verified, or the task is explicitly documentation-only.
- The documentation task has an owner, affected surfaces or no-change hypothesis, and verification command.

## Inspect And Update

Read the active delta/change, canonical target, source/tests, build manifests, API/IaC, CI, and existing documentation relevant to the scope. Update only real owners:

- canonical capability candidate and durable contracts;
- architecture/repository maps and ADRs for durable decisions;
- developer, testing, API, operations, CI, runbook, README, or public docs actually affected;
- durable AI context only when `context_scope: existing`; initialization remains a later explicit decision.

Do not duplicate the active change into project docs. Do not create per-change history files; Git and the archive preserve evolution.

## Validate And Record

- Validate paths, commands, IDs, links, schemas, OpenAPI, and CI expressions using repository-native checks.
- Reject invented commands, stale behavior, secrets, private data, or contradictory test-suite descriptions.
- Record files, evidence, commands, results, and residual claims in the profile's existing artifact.
- If nothing changes, record the inspected surfaces and one evidence-backed `no_documentation_change_reason`.

## Done

- Documentation matches the final code/tests and proposed canonical truth.
- Evidence is stored without forcing extra files.
- Final review can evaluate the exact canonical documentation merge and archive outcome.
