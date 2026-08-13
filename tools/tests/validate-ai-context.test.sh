#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
validator="$repo_root/tools/validate-ai-context.sh"
fixture="$(mktemp -d "${TMPDIR:-/tmp}/validate-ai-context.XXXXXX")"
trap 'rm -rf "$fixture"' EXIT

mkdir -p "$fixture/empty"
if bash "$validator" --root "$fixture/empty" --snapshot missing.md >/dev/null 2>&1; then
  echo "FAIL: missing context passed a requested final snapshot gate" >&2
  exit 1
fi
mkdir -p "$fixture/durable/docs"
printf '%s\n' '# AI Context' > "$fixture/durable/docs/AI-CONTEXT.md"
if bash "$validator" --root "$fixture/durable" >/dev/null 2>&1; then
  echo "FAIL: durable AI context passed without the required snapshot convention" >&2
  exit 1
fi

mkdir -p "$fixture/specs/context/ai-snapshots" "$fixture/specs/features/0001-example-verified"
cp "$repo_root/common/templates/ai-context-snapshot.md" "$fixture/specs/context/ai-snapshots/example.md"
sed -i.bak \
  -e 's/SNAP-<YYYYMMDD>-<NNN>/SNAP-20260724-001/g' \
  -e 's/ART-<FEAT>-SNAPSHOT/ART-0001-SNAPSHOT/' \
  -e 's/FEAT-<NNNN>/FEAT-0001/' \
  -e 's/SPEC-<NNNN>/SPEC-0001/' \
  -e 's/<feature title>/Example/g' \
  -e 's/<spec title>/Example specification/g' \
  -e 's/<Feature>/Example/g' \
  -e 's#specs/features/<number>-<slug>-verified#specs/features/0001-example-verified#' \
  -e 's/<YYYY-MM-DD>/2026-07-24/' \
  -e 's/<commit-or-reviewed-diff>/reviewed-diff/' \
  -e 's/^supersedes:.*/supersedes: none/' \
  -e 's/^superseded_by:.*/superseded_by: none/' \
  -e 's/One short paragraph describing the actor-visible result and why it matters./Example behavior is available./' \
  -e 's/<focused command>/focused-test/' \
  -e 's/<boundary command>/boundary-test/' \
  -e 's/<risk and owner>/none/' \
  -e 's#<owning spec or current durable AI-context path>#specs/features/0001-example-verified/spec.md#' \
  "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"

printf '%s\n' '---' 'status: verified' '---' '' '# Example Spec' \
  > "$fixture/specs/features/0001-example-verified/spec.md"
printf '%s\n' '# Context' '[index](./ai-snapshots/index.md)' > "$fixture/specs/context/README.md"
printf '%s\n' '# Index' '| snapshot_id | status | feature_id | snapshot | spec |' \
  '| SNAP-20260724-001 | verified | FEAT-0001 | [snapshot](./example.md) | [spec](../../features/0001-example-verified/spec.md) |' \
  > "$fixture/specs/context/ai-snapshots/index.md"

bash "$validator" --root "$fixture"
bash "$validator" --root "$fixture" --snapshot specs/context/ai-snapshots/example.md

sed -i.bak 's/^source_revision:.*/source_revision: <revision>/' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"
if bash "$validator" --root "$fixture" >/dev/null 2>&1; then
  echo "FAIL: unresolved snapshot placeholder was accepted" >&2
  exit 1
fi
sed -i.bak 's/^source_revision:.*/source_revision: reviewed-diff/' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"

cp "$fixture/specs/context/ai-snapshots/example.md" "$fixture/specs/context/ai-snapshots/old.md"
sed -i.bak \
  -e 's/SNAP-20260724-001/SNAP-20260723-001/g' \
  -e 's/^status: verified$/status: superseded/' \
  -e 's/^superseded_by: none$/superseded_by: SNAP-20260724-001/' \
  "$fixture/specs/context/ai-snapshots/old.md"
rm "$fixture/specs/context/ai-snapshots/old.md.bak"
sed -i.bak 's/^supersedes: none$/supersedes: SNAP-20260723-001/' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"
printf '%s\n' '| SNAP-20260723-001 | superseded | FEAT-0001 | [snapshot](./old.md) | [spec](../../features/0001-example-verified/spec.md) |' \
  >> "$fixture/specs/context/ai-snapshots/index.md"
bash "$validator" --root "$fixture"

sed -i.bak 's/^superseded_by: SNAP-20260724-001$/superseded_by: none/' "$fixture/specs/context/ai-snapshots/old.md"
rm "$fixture/specs/context/ai-snapshots/old.md.bak"
if bash "$validator" --root "$fixture" >/dev/null 2>&1; then
  echo "FAIL: non-reciprocal supersession was accepted" >&2
  exit 1
fi
sed -i.bak 's/^superseded_by: none$/superseded_by: SNAP-20260724-001/' "$fixture/specs/context/ai-snapshots/old.md"
rm "$fixture/specs/context/ai-snapshots/old.md.bak"

sed -i.bak 's/^status: verified$/status: active/' "$fixture/specs/context/ai-snapshots/example.md"
sed -i.bak 's/^status: verified$/status: active/' "$fixture/specs/features/0001-example-verified/spec.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"
rm "$fixture/specs/features/0001-example-verified/spec.md.bak"
if bash "$validator" --root "$fixture" --snapshot SNAP-20260724-001 >/dev/null 2>&1; then
  echo "FAIL: active snapshot passed the final context gate" >&2
  exit 1
fi
sed -i.bak 's/^status: active$/status: verified/' "$fixture/specs/features/0001-example-verified/spec.md"
rm "$fixture/specs/features/0001-example-verified/spec.md.bak"
if bash "$validator" --root "$fixture" >/dev/null 2>&1; then
  echo "FAIL: snapshot/spec status mismatch was accepted" >&2
  exit 1
fi
sed -i.bak 's/^status: active$/status: verified/' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"

sed -i.bak '/^source_revision:/a\
completed_path: specs/features/0001-example-verified
' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"
if bash "$validator" --root "$fixture" >/dev/null 2>&1; then
  echo "FAIL: legacy snapshot metadata was accepted" >&2
  exit 1
fi

echo "PASS: AI context validator accepts canonical context and rejects missing targets, placeholders, supersession drift, status drift, and legacy metadata"
