---
rule_id: RULE-COMMON_SDD_DOCUMENTATION_GATE
trigger: always_on
description: "Risk-scaled documentation convergence for active SDD changes without ceremonial artifacts."
---

# Common SDD Documentation Gate

Every L1–L3 change evaluates documentation before final review. L0 documentation/agent work is itself validated through repository-native documentation checks and creates no SDD folder.

## Planning

Record a documentation task in the profile's existing `change.md` or `tasks.md`, with workflow ID, affected surfaces or provisional no-change reason, done condition, and verification command. Create `workflow-routing.md` only when routing is independently ambiguous.

## Execution

After behavior and tests are green:

1. invoke `WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW`;
2. inspect and update only affected canonical/project/architecture/testing/operations/public docs;
3. record changed paths, source evidence, commands, and remaining risk in `change.md`, `tasks.md`, or L3 `verification.md`;
4. when no documentation surface changes, record one `no_documentation_change_reason` in an existing profile artifact;
5. run available link, format, schema, and repository-native checks.

Do not create placeholder documentation, `change-summary.md`, `workflow-routing.md`, history entries, or verification files solely to record a no-change result.

## Validation

Final review blocks when documentation contradicts the delta, code, tests, contracts, canonical merge candidate, or operational behavior. The archived change preserves the documentation decision; Git preserves prior versions.
