---
workflow_id: WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW
trigger: automatic
description: "Pause work at the context budget threshold and create a resumable active-change handoff for the next AI agent."
---

# Common SDD Context Checkpoint Workflow

Invoke this workflow when consumed context reaches 60%, when the host warns about compaction, or when the agent can no longer retain the full active-spec state with confidence. The checkpoint is an operational pause and does not change the lifecycle status.

## Threshold Policy

- At 50%, finish only the current microtask and synchronize its evidence.
- At 60%, stop starting new tasks, create the checkpoint, and ask the user to change context.
- At 70% or higher, do not start production edits; only finish a safe atomic operation and write the handoff.
- At 80% or a host compaction warning, stop all non-essential work and produce the handoff immediately.

If the host exposes a context meter, pass it to `tools/create-sdd-context-checkpoint.sh`. If it does not, use a conservative manual checkpoint and say that the percentage is an estimate rather than an observed measurement.

## Preconditions

- An active change exists under `specs/changes/active/<change-id>/`.
- The current task has a stable `T-*` ID, an action-oriented human title, and a single concrete outcome.
- The agent knows the exact next task ID and title or can record a blocker title and the user decision required.
- No new production scope is started after the threshold is reached.

## Phase 1 — Finish Only The Safe Atomic Step

1. Complete the current small step only if stopping in the middle would leave the repository invalid.
2. Run the narrowest relevant check.
3. Do not begin another task, broad refactor, exploratory search, or unrelated cleanup.

## Phase 2 — Synchronize The Active Change

Update the active change before asking for the context change:

- update the profile's `change.md`, and its `tasks.md`/`verification.md` when present, with actual files, task state, commands, failures, decisions, and remaining work;
- update `traceability.yaml` and `workflow-routing.md` only when the selected risk or routing complexity already requires them;
- `parallel-tracks.md`: record ownership and merge state when parallel work exists;
- `handoffs/context-checkpoints/CHECKPOINT-*.md`: create the resumable handoff from `common/templates/context-handoff.md`.

Use the automation when the host provides context usage:

```bash
tools/create-sdd-context-checkpoint.sh \
  --spec specs/changes/active/<change-id> \
  --context-used "$CONTEXT_USED_PERCENT" \
  --current-task T-<NNNN>-<NNN> \
  --current-task-title "<action and current outcome>" \
  --next-task T-<NNNN>-<NNN> \
  --next-task-title "<action and next outcome>" \
  --state-file /path/to/context-state.md
```

The state file must be concise and factual. It must contain completed work, evidence, decisions, blockers, residual risk, and the exact next action. Include the absolute repository/worktree and active-change paths, branch, HEAD SHA, integration base, dirty/staged/untracked paths with owners, canonical targets, real approval references and approved scope, and an existing PR URL if applicable. Fill the template's continuation fields from these facts before presenting the checkpoint. The automation validates required artifacts and appends continuity records; it must not invent semantic task status or test results. If the helper cannot operate on the consumer repository, write the append-only checkpoint and latest pointer there manually using the same template and validate links and `git diff --check`.

## Phase 3 — User Pause

Tell the user:

```text
Preparé un checkpoint para continuar en una sesión nueva.
Motivo: <observed context percentage, host warning, or loss of reliable context; do not invent a measurement>.
Checkpoint: <absolute checkpoint path>

Abre una sesión/pestaña nueva de Devin Desktop en <absolute repository/worktree path> y pega:

"Lee primero <absolute checkpoint path> y después el change activo <absolute change path>.
Verifica la rama <branch>, HEAD <sha> y los cambios pendientes contra el checkpoint.
Continúa con <exact next action> en la misma rama/worktree y el mismo change.
Conserva las aprobaciones registradas dentro de su scope; no repitas tareas verificadas ni crees otra rama o change por cambiar de sesión."

Estado: <current task> | Siguiente acción: <next task/action> | Bloqueos: <none/list>
```

Do not continue implementation in the same context after this request unless the user explicitly chooses to continue and the context budget still permits a safe atomic action.

In Devin Desktop, opening the new tab is the user's step. Do not claim automatic IDE session creation or control transfer without a supported tool and verified result. Do not substitute a subagent chain for the new session. Keep pending edits in place; this pause does not trigger commit, push, archive, or PR delivery.

## Phase 4 — Resume

The next AI reads the latest checkpoint, verifies `git status`, reruns the narrow check, and continues only the stated next task. It updates the selected profile evidence afterward. If the threshold recurs, create a new checkpoint rather than editing the old one.

Verify repository/worktree, branch, HEAD, pending-file ownership, and recorded approvals before writing. Investigate any mismatch without resetting user work. Reuse existing plan/final approvals within their recorded scope; session renewal adds no approval gate. Missing approval evidence or a material scope change follows the normal approval policy.

## Done

- The active change is internally consistent enough for another AI to resume.
- The current and next task IDs and human-readable titles, plus the exact first action, are explicit.
- Commands, evidence, gates, blockers, ownership, and must-not-touch boundaries are recorded.
- The user received a clear request to change context and the checkpoint path.
- No lifecycle status is changed solely because of a context checkpoint; the checkpoint is an operational handoff, not spec evidence.
