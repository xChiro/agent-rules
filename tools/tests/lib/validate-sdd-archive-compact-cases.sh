#!/usr/bin/env bash
# TEST-AICTX-ARCHIVE cases, sourced by validate-sdd-change.test.sh.
# Uses the parent's globals: write_file, write_list, project_root, tmp_dir,
# validator, failed. Each case runs the unchanged validator with --root and
# --files against a fresh mktemp project tree.

assert_compact_status() {
  local expected="$1" label="$2" list="$3" diagnostic="$4" rc=0
  shift 4
  local out
  out="$tmp_dir/compact-${label//[^A-Za-z0-9]/-}.out"
  bash "$validator" --root "$project_root" --files "$list" --risk L1 "$@" >"$out" 2>&1 || rc=$?
  if [[ "$rc" -ne "$expected" ]] || ! grep -qF -- "$diagnostic" "$out"; then
    cat "$out" >&2
    printf 'FAIL: %s\n' "$label" >&2
    failed=1
  else
    printf 'PASS: %s\n' "$label"
  fi
}

test_archived_compact_change() {
  local prod='tools/context-check.sh'
  local prod_test='tools/tests/context-check.test.sh'
  local archive_dir='specs/changes/archive/2026/CHG-compact-context'
  local manifest="$archive_dir/change.md"
  local active_dup='specs/changes/active/CHG-compact-context'
  local absent_dir='specs/changes/archive/2026/CHG-compact-context-absent'
  local full_list missing_test_list absent_list

  # Arrange: production + test + one archived compact L1 package.
  write_file "$prod" '#!/usr/bin/env bash' 'echo context-check'
  write_file "$prod_test" '#!/usr/bin/env bash' 'echo context-check test'
  write_file "$manifest" \
    '---' \
    'change_id: CHG-compact-context' \
    'risk: L1' \
    'status: archived' \
    'canonical_action: not_affected' \
    'canonical_scope: not_affected' \
    'archive_path: specs/changes/archive/2026/CHG-compact-context/' \
    'validation_status: passed' \
    'verified_at: 2026-12-10' \
    'source_revision: reviewed-fixture-diff' \
    '---' \
    '# Scope a context check' \
    '' \
    '## Acceptance And Test Mapping' \
    '- TEST-CONTEXT-001 -> tools/tests/context-check.test.sh' \
    '' \
    '## Evidence' \
    'Reviewed fixture diff implemented the scoped context check; unit' \
    'coverage exercises accept and reject paths.'
  cp "$project_root/$manifest" "$tmp_dir/compact-manifest.valid.md"
  full_list="$(write_list archive-compact "$prod" "$prod_test" "$manifest")"
  missing_test_list="$(write_list archive-compact-no-test "$prod" "$manifest")"
  absent_list="$(write_list archive-compact-absent "$prod" "$prod_test" "$absent_dir/change.md")"

  # TEST-AICTX-ARCHIVE-01: complete archived compact package accepted.
  assert_compact_status 0 'TEST-AICTX-ARCHIVE-01 accepts archived compact L1 evidence' "$full_list" 'PASS: SDD structural evidence for risk L1'

  # TEST-AICTX-ARCHIVE-02: missing validation_status rejected.
  sed '/^validation_status:/d' "$tmp_dir/compact-manifest.valid.md" > "$project_root/$manifest"
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-02 rejects missing validation_status' "$full_list" 'validation_status'
  cp "$tmp_dir/compact-manifest.valid.md" "$project_root/$manifest"

  # TEST-AICTX-ARCHIVE-03: mismatched archive_path rejected.
  sed 's|^archive_path:.*|archive_path: specs/changes/archive/2026/CHG-compact-context-moved/|' \
    "$tmp_dir/compact-manifest.valid.md" > "$project_root/$manifest"
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-03 rejects mismatched archive_path' "$full_list" 'archive_path'
  cp "$tmp_dir/compact-manifest.valid.md" "$project_root/$manifest"

  # TEST-AICTX-ARCHIVE-04: existing active directory for same ID rejected,
  # even though it is not listed in the changed files.
  mkdir -p "$project_root/$active_dup"
  write_file "$active_dup/change.md" '# Active duplicate'
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-04 rejects active duplicate' "$full_list" 'active duplicate'
  rm "$project_root/$active_dup/change.md"
  rmdir "$project_root/$active_dup"

  # TEST-AICTX-ARCHIVE-05: missing changed test still rejected.
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-05 rejects missing changed test' "$missing_test_list" 'without a changed unit/component/integration test'

  # TEST-AICTX-ARCHIVE-06: listed archive manifest absent on disk rejected.
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-06 rejects absent archive manifest' "$absent_list" 'missing compact archive manifest'

  # TEST-AICTX-ARCHIVE-07/-08: an explicit --files list is a caller-provided
  # diff. Without --base the listed manifest is validated even when it is
  # already present at HEAD; with --base HEAD a manifest unchanged since
  # baseline is historic evidence and must not count as new.
  git -C "$project_root" init -q
  git -C "$project_root" add -- "$manifest"
  git -C "$project_root" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm baseline
  assert_compact_status 0 'TEST-AICTX-ARCHIVE-07 accepts listed manifest without --base' "$full_list" 'PASS: SDD structural evidence for risk L1'
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-08 rejects historic manifest with --base HEAD' "$full_list" 'or valid archived package' --base HEAD

  # TEST-AICTX-ARCHIVE-09: a symlinked manifest is rejected before any read.
  mv "$project_root/$manifest" "$tmp_dir/compact-manifest.real.md"
  ln -s "$tmp_dir/compact-manifest.real.md" "$project_root/$manifest"
  assert_compact_status 1 'TEST-AICTX-ARCHIVE-09 rejects symlink manifest' "$full_list" 'must not use a symlink'
  rm "$project_root/$manifest"
  mv "$tmp_dir/compact-manifest.real.md" "$project_root/$manifest"
}
