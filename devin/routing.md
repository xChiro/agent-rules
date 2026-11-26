# Devin Local routing

These skills adapt the canonical agent-rules catalog to Devin Local and Devin CLI.
Read the linked source procedure in full; its lifecycle and gates still apply.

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
   for engineering changes. Do not load the entire catalog into context.
2. Resolve every referenced `WORKFLOW-*`, `SKILL-*`, and `RULE-*` by exact ID in
   `catalog.tsv`. Invoke the mapped skill or read its source and execute it inline.
   A supporting skill does not replace the selected primary workflow.
3. Keep canonical IDs in specs and evidence; `/common-sdd-spec`, for example,
   executes `WORKFLOW-COMMON_SDD_SPEC_WORKFLOW`.
4. Use the consumer project's `specs/` and code paths for task artifacts. Catalog
   files, templates, and tools belong to this checkout. If a required file cannot
   be read, report its exact path before proceeding with dependent work.

Skills support user invocation and model selection. The canonical `trigger`
describes the original routing intent; an `automatic` procedure requires its
documented condition and is not a scheduled job or a Devin hook. An `always_on`
source skill is available on demand here; this adapter does not install global
rules or promise automatic injection on every request.
