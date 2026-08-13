---
snapshot_id: SNAP-<YYYYMMDD>-<NNN>
snapshot_title: <capability title> current context
artifact_id: ART-<CAPABILITY>-SNAPSHOT
artifact_title: AI context snapshot for <capability title>
capability_id: CAP-<slug>
capability_title: <capability title>
status: current
spec_path: specs/capabilities/<capability>/spec.md
archived_change_path: specs/changes/archive/<YYYY>/<change>/
captured_at: <YYYY-MM-DD>
source_revision: <commit-or-reviewed-diff>
supersedes: none | SNAP-<YYYYMMDD>-<NNN>
superseded_by: none | SNAP-<YYYYMMDD>-<NNN>
---

# <Capability> — AI Context Snapshot

## Outcome

One short paragraph describing the actor-visible current result and why it matters.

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
- Applicable coverage/security/quality:

## Residual Risk And Resume

- Residual risk: none | <risk and owner>
- Load next: `<canonical spec or current durable AI-context path>`
