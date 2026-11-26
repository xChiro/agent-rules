---
workflow_id: WORKFLOW-COMMON_SDD_PORTFOLIO_CHANGE_WORKFLOW
trigger: manual
description: "Coordinate one HBK, OrgRadio, or Biaani change across its affected repositories with one plan approval, bounded parallel work, and one final review."
---

# Common SDD Portfolio Change Workflow

Use this workflow as the entry point in the **main Devin session** when one requested outcome may affect multiple repositories within HBK or OrgRadio, or multiple modules in Biaani. Start Devin from the selected project root. The main agent coordinates because a subagent cannot request the user's plan or final decision. Do not cross from one project into another without an explicit new request and plan.

## 1. Discover Read-Only

Read the project-root `AGENTS.md`, then inventory candidate Git repositories under that project. Read each candidate's local `AGENTS.md`, relevant spec index, product contracts, and current Git status only as needed. Use `portfolio-planner` for a bounded read-only investigation when ownership or service boundaries are unclear. Distinguish documented proposals from implemented behavior.

Trace the requested user outcome through producer, consumers, gateway/client, shared library, migrations, deployment configuration, and tests. Identify the **smallest** set of repositories that owns the change; list excluded repositories and why they are unaffected. Do not assume every repository needs an edit. For Biaani, do not invent service repositories or executable tests when the work remains documentation-only.

## 2. Present One Project Plan

Before any active spec write, executable test, or implementation, show one reviewable plan containing:

- the user outcome, affected capabilities, risk level per repository, BDD examples and cross-repository acceptance contract;
- every included repository's absolute path, baseline branch/commit, existing dirty files, owner, change type, active SDD path when needed, and files or boundaries it may edit;
- producer/consumer contract changes, dependency order, compatibility and rollout/rollback sequence;
- per-repository RED test IDs, type/layer/scope, exact commands and expected failures, mapped production files, technical Gate 3 checks, GREEN/BLUE work, and final verification;
- security and PR review triggers, cross-repository integration checks, and the evidence required for completion;
- independent tracks, assigned profiles, non-overlapping write ownership, dependency waves, and a concurrency cap. Default to at most **two simultaneous implementation tracks**; use one when changes depend on each other or parallel work does not save meaningful time or tokens.

Ask **one human question** approving the complete project plan and its tests, including the named repositories and parallel tracks. An approval for one project does not authorize another project. Record the same real approval reference in each affected repository's active change; never invent an approval. L0-only work uses repository-native checks and a concise plan without ceremonial SDD artifacts.

## 3. Execute The Approved Waves

The main agent retains the approved plan and delegates bounded tasks directly to `portfolio-implementer` with one repository, baseline, owned files, contract, test commands, expected output, and must-not-touch paths. Each subagent reads that repository's `AGENTS.md` and runs `/common-sdd-spec` plus `/common-sdd-change-lifecycle` with exactly one language implementation primary when L1–L3 behavior is affected. The project approval covers all named repositories; subagents do not request separate plan or RED approvals.

Run independent repository tracks concurrently only when they have disjoint files and no producer/consumer or shared-resource ordering. Use foreground write-capable subagents unless the needed tools are already permitted for background execution. Keep dependent work in waves: define and verify the producer contract, then implement consumers against it, then run end-to-end or cross-repository checks. Within one Git repository, use sequential edits by default; separate worktrees and an explicit merge owner are required before parallel writers touch that repository. Do not let two agents edit the same file or run conflicting local-resource tests at once.

For every affected scope, run and record actual RED, pass the scoped **technical** Gate 3, implement mapped GREEN, complete BLUE, and run relevant tests. Technical checks, cleanup, coverage, mutation, E2E, security review, and PR/diff review proceed without additional human SDD prompts. Invoke `portfolio-security` for changed trust boundaries or L3 work and `portfolio-pr-reviewer` for independent diff review; reviewers report findings and do not grant approvals or merge. Repair findings within the approved scope and rerun affected checks.

If discovery materially changes behavior, trust boundary, risk, test strategy, production scope, or the repository set, stop affected writes, present one revised **project** plan, and renew plan approval. A failed test or ordinary correction inside the approved scope is not a new approval gate.

## 4. Converge And Ask Once At The End

The main agent collects per-repository diffs, RED/GREEN/BLUE evidence, test and technical-gate results, security/PR findings, and cross-repository contract and integration results. Verify each repository's required SDD profile and record failed or unavailable checks honestly. Do not claim the project is complete while an affected repository or required cross-repository check is blocked.

When all applicable checks pass, present **one final human review** of the complete project result: repository-by-repository changes, shared contract, verification evidence, residual risks, exact canonical merges and archive targets. After that approval, consolidate and archive each affected SDD change through its repository workflow. Do not merge PRs, deploy, publish, or approve risk exceptions on the user's behalf unless separately authorized.

Devin tool-permission prompts are separate from these two SDD decisions and remain governed by the user's CLI permission mode and organization policy. Do not treat a tool permission as approval of the project plan or final result.
