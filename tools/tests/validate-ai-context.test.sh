#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
validator="$repo_root/tools/validate-ai-context.sh"
fixture="$(mktemp -d "${TMPDIR:-/tmp}/validate-ai-context.XXXXXX")"
trap 'rm -rf "$fixture"' EXIT

mkdir -p "$fixture/empty"
bash "$validator" --root "$fixture/empty" >/dev/null
if bash "$validator" --root "$fixture/empty" --snapshot missing.md >/dev/null 2>&1; then
  echo 'FAIL: requested missing snapshot passed' >&2
  exit 1
fi

mkdir -p "$fixture/specs/context/ai-snapshots" \
  "$fixture/specs/capabilities/example" \
  "$fixture/specs/changes/archive/2026/CHG-0001-example"
cp "$repo_root/common/templates/ai-context-snapshot.md" "$fixture/specs/context/ai-snapshots/example.md"
sed -i.bak \
  -e 's/SNAP-<YYYYMMDD>-<NNN>/SNAP-20260813-001/g' \
  -e 's/ART-<CAPABILITY>-SNAPSHOT/ART-EXAMPLE-SNAPSHOT/' \
  -e 's/CAP-<slug>/CAP-example/' \
  -e 's/<capability title>/Example/g' \
  -e 's/<Capability>/Example/g' \
  -e 's#specs/capabilities/<capability>/spec.md#specs/capabilities/example/spec.md#' \
  -e 's#specs/changes/archive/<YYYY>/<change>/#specs/changes/archive/2026/CHG-0001-example/#' \
  -e 's/<YYYY-MM-DD>/2026-08-13/' \
  -e 's/<commit-or-reviewed-diff>/reviewed-diff/' \
  -e 's/^supersedes:.*/supersedes: none/' \
  -e 's/^superseded_by:.*/superseded_by: none/' \
  -e 's/One short paragraph describing the actor-visible current result and why it matters./Example behavior is current./' \
  -e 's/<focused command>/focused-test/' \
  -e 's/<boundary command>/boundary-test/' \
  -e 's/<risk and owner>/none/' \
  -e 's#<canonical spec or current durable AI-context path>#specs/capabilities/example/spec.md#' \
  "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"

printf '%s\n' '---' 'status: current' '---' '# Example capability' > "$fixture/specs/capabilities/example/spec.md"
printf '%s\n' '# Archived change' > "$fixture/specs/changes/archive/2026/CHG-0001-example/change.md"
printf '%s\n' '# Context' '[index](./ai-snapshots/index.md)' > "$fixture/specs/context/README.md"
printf '%s\n' '# Index' \
  '| snapshot_id | status | capability_id | snapshot | canonical_spec | archived_change |' \
  '| SNAP-20260813-001 | current | CAP-example | [snapshot](./example.md) | [spec](../../capabilities/example/spec.md) | [change](../../changes/archive/2026/CHG-0001-example/) |' \
  > "$fixture/specs/context/ai-snapshots/index.md"

bash "$validator" --root "$fixture" >/dev/null
bash "$validator" --root "$fixture" --snapshot specs/context/ai-snapshots/example.md >/dev/null

sed -i.bak 's/^source_revision:.*/source_revision: <revision>/' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"
if bash "$validator" --root "$fixture" >/dev/null 2>&1; then
  echo 'FAIL: unresolved placeholder passed' >&2
  exit 1
fi

echo 'PASS: AI context validator supports stable canonical specs and archived changes'
