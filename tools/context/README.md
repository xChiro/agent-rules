# Canonical phase packs

Python 3.9+, standard library only. Works from the real catalog checkout with
Devin Desktop, OpenHands or another local agent; it starts no agent or service.

```sh
python3 -B /path/to/agent-rules/tools/context/build-phase-pack.py \
  --phase plan --language go --risk L2
```

Phases: `plan`, `implement`, `verify`, `review`, `context`, `consolidate`.
Languages: `none`, `go`, `csharp`, `react`, `web`. Risk: `L0`–`L3`.
Add repeated `--boundary http|persistence|security|ci` for affected boundaries and
`--extra CANONICAL_ID` for applicable primary procedures or omitted specializations.
For example a Go HTTP change adds `--boundary http`; this includes the Go REST
and HTTP integration rules during implementation. Mutation
selection still follows risk; add its workflow when its trigger applies.

The map is a starting selection, not an exhaustive dependency resolver. Read live
project AGENTS, specs, ownership and approvals separately. Follow every applicable
mandatory reference before its dependent work; do not recursively preload future
procedures. L0 emits only risk/coordination sources; executable behavior must first
be classified L1–L3. Higher risk never grants authority to edit, deploy or merge.

Output contains complete deduplicated source bodies, relative paths, source hashes
and a deterministic content hash. Identical inputs give identical output; changing
a source invalidates its hash. No timestamps, summaries, model calls or token
estimates are added. Missing/unknown/unsafe sources reject the whole pack before
stdout. Treat a rejection as blocked context, never permission to omit a rule.

Reuse loaded bodies while available and unchanged. After compaction reload the
current phase; do not append old packs repeatedly. Store full tool logs outside
the prompt and present results, reproducible failures and evidence paths.

Validate with `python3 -B tools/tests/phase-packs.test.py`. Its process-level tests
exercise the CLI against real and isolated catalog files: phase/language/risk
selection, stable full bodies, deduplication, missing/unknown IDs, tampered metadata
and outside-root symlinks. Catalog adapter tests exercise installed routing. There
is no running product/API/browser journey here; product E2E is not applicable to
this local renderer. No Domain production exists in this tooling slice.
