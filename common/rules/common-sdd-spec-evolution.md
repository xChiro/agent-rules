---
rule_id: RULE-COMMON_SDD_SPEC_EVOLUTION
trigger: model_decision
description: "Controlled evolution of active change deltas and living canonical capability specs."
---

# SDD Spec Evolution

The active change is the mutable proposal; the canonical capability spec is current published truth. During implementation, discoveries update the active profile after approval. Canonical specs change only during final consolidation.

## Discovery Protocol

When evidence changes behavior, contract, architecture, risk, test strategy, scope, sequencing, or ownership:

1. pause the current microtask and keep production locked;
2. classify the finding and analyze impact on delta, design, tasks/tests, gates, documentation, rollback, and canonical targets;
3. show evidence, proposed active-change edit, alternatives, affected IDs/files, gate reset, and resume action;
4. obtain human approval;
5. update only affected profile artifacts and repeat affected gates.

Git preserves intermediate revisions. Do not create a history file or adjustment artifact unless L3 governance explicitly requires one.

## Canonical Evolution

After final approval, `WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW` applies ADDED/MODIFIED/REMOVED behavior to the stable canonical capability. Git and the archived change preserve prior truth. A later evolution creates another active change against the same canonical path, not another permanent feature spec.

Never lower risk, weaken tests, rewrite archived evidence, or edit canonical truth early to make implementation appear aligned.
