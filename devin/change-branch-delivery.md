# Devin change branches and PR delivery

Apply this policy to each approved L1–L3 SDD delivery in a Git repository. The main Devin session owns Git operations and the final report. A subagent may edit only its assigned worktree and must not switch branches, commit, push, or open a PR unless the main session explicitly assigns that repository's delivery ownership. Repository-specific `AGENTS.md` rules may choose another integration branch or hosting CLI; record that choice in the plan.

## Before approval: inspect, do not move work

Consult [concurrent feature work](../common/rules/common-concurrent-feature-work.md) and the repository's shared registry during discovery. Before the first write, atomically register this session's branch/worktree, scope and dependencies. Independent concurrent features require separate branches and worktrees, resource reservations for local testing, and a recorded integration owner; a clean checkout alone does not prove no other feature is active.

For every affected repository, record the repository root, `git status --short`, current branch, remotes, and the current `staging` tip. Identify existing uncommitted, staged, and untracked files. Record which change owns each in-scope path. Never assume changes already present on the current branch belong to the newly approved change. Do not reset, stash, cherry-pick, or clean unrelated work to make the tree appear ready.

The reviewable plan names one feature branch per repository, its `staging` base, the owned change IDs, the remote (normally `origin`), and the files it will own. A delivery may include related, approved changes that can be reviewed, verified and reverted together. Name the expected local branch, worktree and remote branch for post-merge cleanup in the plan; capture the operator's cleanup authorization with that scope. For a multi-repository outcome, each repository gets its own branch and PR; the project plan links them. If `staging` is absent or the remote is unclear, resolve the repository's actual integration branch before implementation and record the exception. Do not silently branch from the current branch or from `main`.

## After plan approval: create an isolated branch

Before creating the active SDD folder or writing tests or production code, fetch the integration branch and create `feature/<change-id>-<short-slug>` from the current `<remote>/staging` tip. Record the base commit SHA in the active change. Use a separate worktree when the current checkout has unrelated work, is on another active change, or parallel writers need isolation. Keep the existing checkout and its pending changes intact. A branch name already used for a different change must not be reused.

If the approved change already has local edits, identify and transfer only its reviewed paths or commits into the isolated branch. Show the exact transfer in the plan or revised plan. Never carry over the entire dirty tree or an unrelated branch history. If ownership cannot be established safely, stop the transfer and ask for that specific decision; continue work that does not depend on it.

Keep implementation, review fixes, canonical consolidation and archive movement together in the delivery branch. Add deployment evidence to the delivery record or existing tracking item. Include any required tracked consolidation before opening the implementation PR. Before delivery, confirm the recorded base is an ancestor of `HEAD` and inspect the complete `<remote>/staging...HEAD` diff for unrelated commits or files. If `staging` advances, fetch and reconcile the branch using the repository's normal policy, then rerun affected checks. Do not force-push shared branches.

## Before STG deployment or PR creation: deploy and test locally

Reserve isolated ports, runtime names and data namespaces before local startup. If a dependency must be shared, reserve exclusive use for the test window. Coordinate any authorized shared integration or STG deployment through the same registry and its integration/deployment reservations; preserve other features' testing windows and revalidate affected behavior after the target base changes.

Apply the [local deployment gate](../common/rules/common-sdd-agentic-discipline.md#local-deployment-before-stg-and-pr-creation) before any STG deployment or PR creation, including draft PRs. Deploy/start the changed application locally, test affected behavior through its real entry point, and include the commands, local entry point, tested revision/state, results, and user testing instructions in the final review and PR verification evidence. If the project has no working local deployment method, explain the blocker and ask the user how to proceed; keep STG deployment and PR creation blocked until it is resolved or the user explicitly decides otherwise for this change. Documentation-only and agent-configuration work uses native checks with an explicit not-applicable reason.

## After final approval and successful archive: deliver

The final human SDD approval authorizes canonical consolidation, archive, and this change's commit, push, and PR. After archive validation succeeds:

1. Confirm there is no active duplicate and the canonical spec, index, archive metadata, and source agree. Run required repository-native checks and `git diff --check`.
2. Review `git status --short` and the full branch diff against `<remote>/staging`. Stage only paths owned by the approved change, inspect `git diff --cached --stat` and `git diff --cached`, and exclude secrets, generated noise, and unrelated edits. Commit the complete implementation, evidence, canonical update, and archive together with a message such as `feat(<scope>): <outcome> (CHG-0001)`; use `fix` or `docs` when appropriate.
3. Push the feature branch to the repository's remote with upstream tracking. Open one PR targeting `staging` (or the documented integration branch) with the change ID, outcome, scope, verification results, risks, and links to the archived change. For GitHub, check for an existing PR for this head and base before using `gh pr create` and reuse it. Open the PR after local verification. When the repository promotes through a PR, group the verified staging changes authorized for the same release into one promotion.
4. Verify the PR URL, head, base, and included commits. Report the repository, branch, commit SHA, PR URL, checks run, and any pending CI or review. Do not merge or deploy to shared/remote environments without separate authorization.

An archive is not reported as delivered until the commit, push, and PR are verified. If authentication, network, branch protection, or PR creation blocks delivery, preserve the committed branch and archive, report the exact failed step and branch/SHA, and give the precise remaining action. Do not claim a PR exists without its verified URL.

L0 documentation or agent-configuration work has no SDD archive. If the user asks for a PR, use the same isolation and delivery checks after its repository-native review; do not invent an SDD approval gate.

## Post-merge closeout

Record an owner at delivery and keep the task pending until merge and cleanup
are verified. If the task is handed off before merge, record the recipient,
PR, next action and review date in the existing coordination record.

1. Verify the current destination in `origin` and the exact tip of each branch
   being removed. For a squash or rebase, verify the merged PR head and that
   its recorded merge result is contained in the current destination. Keep
   protected branches, release branches, forks and branches used by open PRs.
2. Reuse the operator's existing authorization for the named branch, worktree
   and owned resources. When the repository has approved automatic head-branch
   deletion, verify the result after merge. For an authorized manual remote
   deletion, require the exact verified SHA as the deletion lease.
3. Verify ownership before stopping processes or releasing reservations.
   Inspect tracked, untracked and ignored worktree contents and check for an
   active session, lock or another pending integration. Preserve required
   harness state and evidence under the common Git directory before removal.
   Use `git worktree remove` for a clean, authorized linked worktree.
4. Delete the authorized local branch after the worktree is removed and the
   tip is verified. When Git's ordinary deletion rejects a squash or rebase,
   require exact authorization for the exceptional removal and recheck the SHA
   and merged PR proof. Verify local and remote results.
5. Record PR, target, merged SHA, evidence location, cleanup results, and
   remaining tasks outside the disposable worktree. Retry incomplete cleanup
   from that record. When the change is abandoned, record explicit closure
   and separately verify preservation or authorization to discard its work.
