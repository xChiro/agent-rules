---
handoff_id: HANDOFF-<CHANGE>-CONTEXT-<NNN>
handoff_title: Continue <human-readable current work>
change_id: CHG-<NNNN>
change_title: <human-readable change title>
capability_id: CAP-<SLUG>
capability_title: <human-readable capability title>
artifact_id: ART-<CHANGE>-CONTEXT-HANDOFF
artifact_title: Context continuation handoff for <change title>
checkpoint_id: CHECKPOINT-<YYYYMMDD>-<HHMMSS>
checkpoint_title: Pause after <human-readable completed outcome>
context_used_percent: <PERCENT>
current_task_id: CURRENT-TASK-ID
current_task_title: <human-readable current task title>
next_task_id: NEXT-TASK-ID
next_task_title: <human-readable next task title or blocker>
status: ready_for_next_context
---

# Context Handoff

This is an interim append-only continuation record. Read it before resuming the active change.

## Current Task

- Objective:
- Done when:
- Current step:
- Risk level:
- Owner/track:

## Completed In This Context

- Tasks completed:
- Files changed:
- Active-change artifacts updated:
- Decisions finalized:

## Evidence

- Commands run and results:
- RED/GREEN/REFACTOR status:
- Gates passed/still required:
- Test IDs and artifact links:

## Continuation

- Exact first action:
- Next task and dependencies:
- Files/modules owned:
- Files/modules that must not be touched:
- User decision requested:

## Risks And Blockers

- Open questions/blockers:
- Residual risk:
- Known failures or flaky checks:

## Resume Checklist

- [ ] Read this checkpoint, the active change, and its canonical capability.
- [ ] Confirm `git status` and the current task.
- [ ] Rerun the smallest recorded verification command.
- [ ] Continue only the stated next task.
- [ ] Update the selected risk-profile evidence after the next microtask.
