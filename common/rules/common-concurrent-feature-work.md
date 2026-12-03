---
rule_id: RULE-COMMON_CONCURRENT_FEATURE_WORK
trigger: model_decision
description: "Coordinate independent feature sessions with a shared registry, isolated worktrees and runtimes, and serialized integration and deployment."
---

# Concurrent Feature Work

Apply before writes when another agent/session may work in the same repository or use the same local or STG environment. This coordinates independent changes as well as tracks within one change; a feature's `parallel-tracks.md` cannot discover other sessions. These are agent-executed coordination checks, not additional human approval gates or permission to spawn agents.

## Shared Registry And Atomic Reservations

Resolve the absolute Git common directory with `git rev-parse --path-format=absolute --git-common-dir`. All linked worktrees use `<git-common-dir>/agent-coordination/registry.json`, outside tracked source. Inspect this registry and `git worktree list --porcelain` at session start/resume, before claiming scope or resources, and before integration/deployment. Register before the first write even if no other session is currently listed. Read-only reviewers need no write reservation.

The registry contains `version: 1`, `integration_owner`, `sessions`, and `resources`. Each session records a unique `session_id`, change ID or L0 task label, agent, absolute worktree path, branch, base SHA, current HEAD, owned files/modules, affected contracts/migrations/capabilities, dependencies, status, UTC update time, and existing evidence/PR links. Each resource reservation records its name, owner session, purpose, ports or namespace, tested/deployed SHA when applicable, and status. Never store secrets.

Serialize registry updates with atomic `mkdir <registry-directory>/registry.lock`; record the lock holder/session and UTC creation time inside it. After acquiring the lock, reread the registry, check conflicts, then write a temporary file in the same directory and atomically rename it over `registry.json`. Initialize only when absent; preserve other sessions and unknown fields. Release only the lock acquired by this operation. Hold this lock only for the short registry transaction, never during implementation, tests, user review, or deployment. A resource reservation persists in the registry after this update lock is released.

If the lock is occupied, do independent read-only work and retry with bounded waits. Do not delete another session's lock or reservation based only on age. Check the recorded owner and actual process/worktree/resource state; transfer or recover ownership only with verified termination and no active operation, an explicit owner handoff, or a user decision when ambiguous. Malformed or unreadable registry state blocks affected writes rather than silently creating a replacement.

A Git common directory coordinates only its linked worktrees. Independent clones, machines, or agents without access to it must use one explicitly agreed shared coordination service/location with equivalent atomic reservations before sharing write scopes or deployment targets. Record that location in each session. Never claim a local registry protects remote agents that cannot read it. If no common coordinator is available, isolate their runtimes and serialize shared integration/deployment through the designated owner; ask the user only when ownership cannot be resolved.

## One Feature, One Branch, One Worktree

Give each concurrent feature its own branch and absolute worktree path, following the repository's integration-base policy. Each write-capable agent has exclusive ownership of its worktree; multiple agents may use it only sequentially through an explicit handoff. Never switch another session's branch or edit, stage, commit, stash, reset, clean, or remove its checkout. Preserve unrelated work. Read-only review of another worktree is allowed.

Before reserving or expanding scope, compare all active reservations and inspect the actual code/contracts. Disjoint files alone do not establish independence: check shared APIs/events, business invariants, schemas/migrations, generated outputs, dependency manifests/lockfiles, routing/DI, and canonical specs/indexes. Reserve shared surfaces before editing them. If scope overlaps, record the dependency and serialize that part or explicitly transfer ownership; continue independent tasks. A material change to approved behavior/scope still follows the existing plan-adjustment gate.

Do not start a feature from another feature's unintegrated branch by accident. If a dependent branch is intentional, record the parent SHA, delivery order, and PR base/retarget plan. Keep each feature's diff and evidence identifiable. Coordinate change IDs and migration identifiers in the registry so two worktrees do not allocate the same identifier.

## Isolate Local Runtime And Test State

Reserve runtime resources before startup: ports, Compose project/container names, networks, volumes, database/schema/table namespaces, queues, buckets, fixture directories, and mutable test data. Derive unique names from the registered change/session. Verify the chosen ports/resources are actually available; the registry is not proof they are free. Record startup/stop commands, local entry point, worktree and tested SHA/state in existing evidence.

Shared read-only dependencies may remain shared. If a gateway, database, emulator, fixed port, or other mutable resource cannot be isolated, reserve exclusive use and run dependent tests/deployments by turns. Never stop/rebuild another feature's service, replace its gateway route, reset its data, or run broad cleanup such as shared `docker compose down -v`. If isolation or ownership cannot be established, stop only the dependent operation and explain the blocker. Apply the existing local deployment gate before STG or PR creation.

## One Integration Owner And One Shared Deployment At A Time

Record one integration owner per repository, with explicit handoff if it changes. Feature owners may prepare their branches and PRs independently; only the integration owner coordinates the order of changes to the shared integration branch under the user's existing merge authorization. This role does not grant permission to merge or deploy.

Before an authorized integration, reserve `integration:<repository>` atomically. Check dependencies, fetch the current target tip, reconcile using repository policy, and inspect the complete diff. Run affected tests and local application checks on the reconciled code; conflict-free Git merges are not proof of compatible behavior. Integrate one feature at a time. Record the resulting target SHA, then have subsequent features refresh their base and affected evidence. Never reuse tests from an older combined state as proof for the new one. Prefer required target-branch checks or a merge queue when available.

Reserve `deploy:<environment>:<target>` for the full STG/shared-environment deployment and verification window. All repositories deploying to the same target must consult the same resource registry/coordinator, whose location is recorded in their sessions; a per-repository lock alone is insufficient. Record the deployer, exact revision(s), affected services, verification result, and rollback reference. Do not overwrite another feature's active testing window. Release after verification and the agreed testing window, or hand off explicitly; a failed deployment keeps ownership until recovery or handoff is recorded.

## Handoff And Completion

Refresh registry state when ownership, scope, HEAD, resources, or lifecycle status changes. Context checkpoints include the registry location and session/resource IDs; a resumed session verifies state before continuing and explicitly takes over from the previous session. Do not infer abandonment from an old timestamp.

On completion, mark the session finished, record its final SHA/PR and remaining dependencies, and release only its own unused reservations. Keep resources needed for user testing reserved and report their owner/status. After the PR merge is verified or the user explicitly closes the change, perform housekeeping: stop only processes owned by the change, inspect the owned worktree including untracked and ignored files, remove it with `git worktree remove` (never `rm -rf`; use Git's force option only after explicit confirmation that remaining files are disposable), and delete the local feature branch with `git branch -d` only after verifying its commit is merged or preserved on the remote. Preserve unrelated work, follow any stricter delivery policy such as Devin's change-branch delivery, and report exactly what was removed and what was intentionally preserved. The registry is operational coordination, not committed product documentation or a substitute for SDD evidence; it does not automatically enforce locks against nonparticipating tools or agents.
