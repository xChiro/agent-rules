# Devin Local routing

These skills adapt the canonical agent-rules catalog to Devin Local and Devin CLI.
Read the linked source procedure in full; its lifecycle and gates still apply.
For approved L1–L3 changes, also follow [change branches and PR delivery](change-branch-delivery.md): create an isolated feature branch from `staging` immediately after plan approval; commit, push, and open a PR after successful final approval and archive; then clean up only the change's owned local processes, worktree, and branch after merge or explicit completion, preserving unrelated work (workspace housekeeping, distinct from the code-quality clean-up gate). The main session owns delivery unless explicitly delegated for one repository.

Before any writes, follow [concurrent feature work](../common/rules/common-concurrent-feature-work.md): check other sessions/worktrees and atomically register scope, even for an initially solo session. Concurrent features use separate branches/worktrees and isolated or reserved local resources; shared integration/STG operations have one owner and run by turns.

## Locate the catalog

The checkout root is the parent of this `devin/` directory. Installed skill
directories are symlinks into this checkout. Resolve those symlinks before resolving
Markdown links. For example, use `Path(skill_file).resolve()` in Python; the root
is then `skill_file.parents[3]`. Treat paths below as relative to that checkout.

- [catalog.tsv](catalog.tsv) maps each exact canonical ID to a source file and,
  for workflows and skills, a native Devin skill name.
- `common/workflows/` owns common workflow procedures.
- `languages/<language>/workflows/` owns language procedures.
- `common/rules/` and `languages/<language>/rules/` own referenced rules.
- `common/templates/` owns evidence and handoff templates.
- `tools/` owns catalog validators and checkpoint helpers. Run them by absolute
  checkout path when absent from the consumer project, keeping the consumer cwd
  and passing its project/spec paths as required by each helper.

## Execute the selected procedure

1. Read the selected canonical source, then only the common rules, language
   baseline, and boundary rules needed by that phase. Use the shared
   [senior engineering baseline](../common/skills/common-senior-engineering-style-skill.md)
   for engineering changes. Follow the [phase loading map](../common/phase-loading.md)
   to select supporting sources. Do not load the entire catalog into context.
2. Use the [phase-pack utility](../tools/context/README.md) from this real checkout
   for complete deduplicated current-phase sources. Resolve applicable referenced
   `WORKFLOW-*`, `SKILL-*`, and `RULE-*` by exact ID in `catalog.tsv` before their
   dependent action; defer future-phase references. Invoke the mapped skill or
   read its complete source and execute it inline.
   A supporting skill does not replace the selected primary workflow.
3. Keep canonical IDs in specs and evidence; `/common-sdd-spec`, for example,
   executes `WORKFLOW-COMMON_SDD_SPEC_WORKFLOW`.
4. Use the consumer project's `specs/` and code paths for task artifacts. Catalog
   files, templates, and tools belong to this checkout. If a required file cannot
   be read, report its exact path before proceeding with dependent work.

## Reuse context without skipping requirements

- At the context checkpoint trigger, follow `WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW`. Save factual continuity and a ready-to-paste prompt, then ask the user to open a new Devin Desktop session in the same branch/worktree. Session renewal preserves the active change and recorded approvals; do not promise automatic tab creation or use subagent chains to replace it.
- Read this router once per retained context. Reuse a previously read procedure or rule only while its full requirements remain available and its source has not changed. After compaction or an uncertain handoff, reload the applicable sources; a summary is not a substitute for required procedures.
- Resolve IDs by exact matching rows in `catalog.tsv`, rather than loading the full catalog. Load only the current phase's required rules, actual runtime baseline, and triggered boundaries. Follow every required reference before its dependent action; defer future-phase detail until that phase.
- Track already-read source paths and revisions in the retained context. Reuse them while their full requirements remain available; load a new phase's required sources before its first dependent action. No extra tracking artifact is required. Read the full applicable procedure with bounded tool output; continue reading when output is truncated.
- Supporting workflows inherit the approved plan, parent lifecycle, and evidence already recorded. Reference that evidence by path/ID; do not duplicate the plan or gate transcript in new files. Rerun checks when a gate requires it or affected inputs changed.
- Preserve canonical gates, evidence, IDs, and scope. Resolve supporting workflows as Devin skills, or execute their complete source inline when invocation is unavailable.
- Give subagents the approved task, baseline, owned paths, relevant evidence links, and expected output. They must read their applicable rules; do not send the entire conversation or unrelated catalog. Return findings and evidence, avoiding copies of unchanged source or successful raw logs. Keep failure details sufficient to reproduce.

Skills support user invocation and model selection. The canonical `trigger`
describes the original routing intent; an `automatic` procedure requires its
documented condition and is not a scheduled job or a Devin hook. An `always_on`
source skill is available on demand here; this adapter does not install global
rules or promise automatic injection on every request.
