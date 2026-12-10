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

# TEST-AICTX-TARGET — scoped validation must ignore unrelated snapshot debt.
snapshot_dir="$fixture/specs/context/ai-snapshots"
unrelated="$snapshot_dir/unrelated.md"

# Arrange: legacy unrelated snapshot linked once in the index.
printf '%s\n' '---' 'snapshot_id: SNAP-20260701-001' 'status: verified' '---' '' '# Legacy unrelated snapshot' > "$unrelated"
printf '%s\n' '| SNAP-20260701-001 | verified | CAP-legacy | [unrelated](./unrelated.md) | [spec](../../capabilities/example/spec.md) | [change](../../changes/archive/2026/CHG-0001-example/) |' >> "$snapshot_dir/index.md"
cp "$snapshot_dir/index.md" "$fixture/index.pristine"

check_scoped() { # label snapshot_arg pass|fail diagnostic-pattern
  local label="$1" snap="$2" want="$3" pattern="$4" rc=0
  local out="$fixture/$label.out"
  # Act
  bash "$validator" --root "$fixture" --snapshot "$snap" >"$out" 2>&1 || rc=$?
  # Assert
  if [[ $want == pass ]]; then
    [[ $rc -eq 0 ]] || { cat "$out" >&2; echo "FAIL $label: scoped validation rejected a clean target" >&2; exit 1; }
  else
    [[ $rc -ne 0 ]] || { cat "$out" >&2; echo "FAIL $label: scoped validation accepted invalid evidence" >&2; exit 1; }
    grep -Eiq "$pattern" "$out" || { cat "$out" >&2; echo "FAIL $label: rejection output missing diagnostic /$pattern/" >&2; exit 1; }
  fi
}

# TEST-AICTX-TARGET-01 — scoped run passes despite unrelated legacy debt.
check_scoped TEST-AICTX-TARGET-01 specs/context/ai-snapshots/example.md pass ''

# TEST-AICTX-TARGET-02 — unscoped audit still fails and names the unrelated debt.
# Act
global_out="$fixture/global.out"; rc=0
bash "$validator" --root "$fixture" >"$global_out" 2>&1 || rc=$?
# Assert
if [[ $rc -eq 0 ]]; then cat "$global_out" >&2; echo 'FAIL TEST-AICTX-TARGET-02: global audit passed with unrelated debt' >&2; exit 1; fi
grep -q 'unrelated\.md' "$global_out" || { cat "$global_out" >&2; echo 'FAIL TEST-AICTX-TARGET-02: global failure did not mention unrelated.md' >&2; exit 1; }

# TEST-AICTX-TARGET-03 — ambiguous snapshot ID is rejected for a selected target.
# Arrange
cp "$snapshot_dir/example.md" "$snapshot_dir/example-dup.md"
sed -i.bak 's/^capability_id:.*/capability_id: CAP-other/' "$snapshot_dir/example-dup.md" && rm "$snapshot_dir/example-dup.md.bak"
printf '%s\n' '| SNAP-20260813-001 | current | CAP-other | [dup](./example-dup.md) | [spec](../../capabilities/example/spec.md) | [change](../../changes/archive/2026/CHG-0001-example/) |' >> "$snapshot_dir/index.md"
check_scoped TEST-AICTX-TARGET-03 SNAP-20260813-001 fail 'ambiguous snapshot target'
rm "$snapshot_dir/example-dup.md"; cp "$fixture/index.pristine" "$snapshot_dir/index.md"

# TEST-AICTX-TARGET-04 — a second current snapshot for one capability is rejected.
# Arrange
cp "$snapshot_dir/example.md" "$snapshot_dir/second.md"
sed -i.bak 's/^snapshot_id:.*/snapshot_id: SNAP-20260814-001/' "$snapshot_dir/second.md" && rm "$snapshot_dir/second.md.bak"
printf '%s\n' '| SNAP-20260814-001 | current | CAP-example | [second](./second.md) | [spec](../../capabilities/example/spec.md) | [change](../../changes/archive/2026/CHG-0001-example/) |' >> "$snapshot_dir/index.md"
check_scoped TEST-AICTX-TARGET-04 specs/context/ai-snapshots/example.md fail 'multiple current|SNAP-20260814-001|CAP-example'
rm "$snapshot_dir/second.md"; cp "$fixture/index.pristine" "$snapshot_dir/index.md"

# TEST-AICTX-TARGET-05 — a broken link to the selected snapshot is rejected.
# Arrange
sed 's#(./example.md)#(./missing-example.md)#' "$snapshot_dir/index.md" >"$snapshot_dir/index.md.new"
mv "$snapshot_dir/index.md.new" "$snapshot_dir/index.md"
check_scoped TEST-AICTX-TARGET-05 specs/context/ai-snapshots/example.md fail 'own index row'
cp "$fixture/index.pristine" "$snapshot_dir/index.md"

# TEST-AICTX-TARGET-06 — missing reciprocal supersession is rejected.
# Arrange
sed -i.bak 's/^supersedes:.*/supersedes: SNAP-20260601-001/' "$snapshot_dir/example.md" && rm "$snapshot_dir/example.md.bak"
check_scoped TEST-AICTX-TARGET-06 specs/context/ai-snapshots/example.md fail 'has no reciprocal valid supersedes link'
sed -i.bak 's/^supersedes:.*/supersedes: none/' "$snapshot_dir/example.md" && rm "$snapshot_dir/example.md.bak"

# TEST-AICTX-TARGET-07 — swapped index row links are rejected for the target.
# Arrange
sed -e 's#](./example\.md)#](./SWAP-TOKEN.md)#' \
    -e 's#](./unrelated\.md)#](./example.md)#' \
    -e 's#](./SWAP-TOKEN\.md)#](./unrelated.md)#' \
    "$snapshot_dir/index.md" >"$snapshot_dir/index.md.swapped"
mv "$snapshot_dir/index.md.swapped" "$snapshot_dir/index.md"
check_scoped TEST-AICTX-TARGET-07 specs/context/ai-snapshots/example.md fail 'own index row|index row.*snapshot'
cp "$fixture/index.pristine" "$snapshot_dir/index.md"

# Restore the pre-fixture index baseline and drop the unrelated legacy snapshot
# so the placeholder negative isolates its own diagnostic.
grep -v 'unrelated' "$snapshot_dir/index.md" >"$snapshot_dir/index.md.new"
mv "$snapshot_dir/index.md.new" "$snapshot_dir/index.md"
rm "$unrelated"

sed -i.bak 's/^source_revision:.*/source_revision: <revision>/' "$fixture/specs/context/ai-snapshots/example.md"
rm "$fixture/specs/context/ai-snapshots/example.md.bak"
if bash "$validator" --root "$fixture" >/dev/null 2>&1; then
  echo 'FAIL: unresolved placeholder passed' >&2
  exit 1
fi

echo 'PASS: AI context validator supports stable canonical specs and archived changes'
