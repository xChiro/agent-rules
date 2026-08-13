---
snapshot_id: SNAP-<YYYYMMDD>-<NNN>
snapshot_title: <feature title> verified context
artifact_id: ART-<FEAT>-SNAPSHOT
artifact_title: AI context snapshot for <feature title>
feature_id: FEAT-<NNNN>
feature_title: <feature title>
spec_id: SPEC-<NNNN>
spec_title: <spec title>
status: verified
spec_path: specs/features/<number>-<slug>-verified
captured_at: <YYYY-MM-DD>
source_revision: <commit-or-reviewed-diff>
supersedes: none | SNAP-<YYYYMMDD>-<NNN>
superseded_by: none | SNAP-<YYYYMMDD>-<NNN>
---

# <Feature> — AI Context Snapshot

## Outcome

One short paragraph describing the actor-visible result and why it matters.

## Contract

- Public behavior:
- Compatibility:
- Explicit non-goals:

## Architecture And Ownership

- Owning capability/module:
- Domain/Application decision:
- Boundary/adapters/composition:

## Verification

- `<focused command>` — pass | fail with owned exception
- `<boundary command>` — pass | not affected
- Coverage/security/quality:

## Residual Risk And Resume

- Residual risk: none | <risk and owner>
- Load next: `<owning spec or current durable AI-context path>`
