#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/../.." && pwd)"
validator="$repo_root/tools/validate-sdd-change.sh"
tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/validate-sdd-change.XXXXXX")"
trap 'rm -rf "$tmp_dir"' EXIT
project_root="$tmp_dir/project"
mkdir -p "$project_root"
failed=0

write_file() {
  local path="$1"
  shift
  mkdir -p "$(dirname "$project_root/$path")"
  printf '%s\n' "$@" > "$project_root/$path"
}

write_list() {
  local name="$1"
  shift
  local path="$tmp_dir/$name.files"
  printf '%s\n' "$@" > "$path"
  printf '%s\n' "$path"
}

assert_status() {
  local expected="$1" title="$2" list="$3"
  shift 3
  local actual=0
  PROJECT_ROOT="$project_root" CHANGED_FILE_LIST="$list" bash "$validator" "$@" >/dev/null 2>&1 || actual=$?
  if [[ "$actual" -ne "$expected" ]]; then
    printf 'FAIL: %s (expected %s, got %s)\n' "$title" "$expected" "$actual" >&2
    failed=1
  else
    printf 'PASS: %s\n' "$title"
  fi
}

write_file README.md '# Documentation only'
l0_list="$(write_list l0 README.md)"
assert_status 0 'L0 needs no SDD folder' "$l0_list" --risk L0

write_file specs/features/0001-legacy-verified/spec.md '# Legacy'
legacy_list="$(write_list legacy specs/features/0001-legacy-verified/spec.md)"
assert_status 1 'legacy feature specs are read-only before migration' "$legacy_list" --risk L1

write_file src/widget.tsx 'export const Widget = () => null'
write_file src/widget.test.tsx 'test("renders", () => {})'
write_file specs/changes/active/CHG-0001-widget/change.md \
  '---' 'change_id: CHG-0001' 'risk: L1' 'canonical_action: modify' '---' \
  '# Widget change' '## Canonical Delta' '## MODIFIED' \
  '## Acceptance And Test Mapping' 'REQ-widget-001 -> TEST-0001-001 -> src/widget.test.tsx' \
  '## RED GREEN REFACTOR' 'RED: missing behavior' 'GREEN: passed'
l1_list="$(write_list l1 src/widget.tsx src/widget.test.tsx specs/changes/active/CHG-0001-widget/change.md)"
assert_status 0 'L1 accepts one compact change file' "$l1_list" --risk L1

write_file specs/changes/active/CHG-0004-widget-active/change.md '# Invalid status suffix'
status_suffix_list="$(write_list status-suffix src/widget.tsx src/widget.test.tsx specs/changes/active/CHG-0004-widget-active/change.md)"
assert_status 1 'active change folders reject lifecycle suffixes' "$status_suffix_list" --risk L1
l1_missing="$(write_list l1-missing src/widget.tsx src/widget.test.tsx)"
assert_status 1 'L1 rejects production without compact change' "$l1_missing" --risk L1

change_dir='specs/changes/active/CHG-0002-notification-policy'
write_file src/notification.go 'package notification'
write_file src/notification_test.go 'package notification'
write_file "$change_dir/change.md" \
  '---' 'change_id: CHG-0002' 'risk: L2' 'canonical_action: modify' '---' \
  '# Notification policy change'
write_file "$change_dir/delta.md" \
  '# Delta' '## ADDED' '### REQ-notification-001 — Retry notifications' \
  'Given a failed delivery' 'When retry is allowed' 'Then delivery is retried'
write_file "$change_dir/design.md" \
  '# Design' '## Domain Model And Business Policy' \
  'Business capability: notifications' 'Ubiquitous language: delivery and retry' \
  'Policy owner: RetryPolicy aggregate' 'Invariant: retry limit is never exceeded' \
  'Domain event: NotificationRetried' 'Counterexample: retry after exhaustion' \
  'layer_scope:' '  domain: affected' '  application: affected' \
  '  boundary: not_affected' '  infrastructure: not_affected' \
  '  interface: not_affected' '  composition: not_affected'
write_file "$change_dir/tasks.md" \
  '# Tasks And Evidence' \
  '- T-0002-001 development_layer: application' \
  '  test_layer: application' '  depends_on_test_layer: none' \
  '  test_id: TEST-0002-001' '  expected_red_reason: retry use case missing' \
  '  mapped_production_files: src/notification.go' \
  '  Gate 3-APPLICATION: passed' \
  '- T-0002-002 development_layer: domain' \
  '  depends_on: T-0002-001 RED' '  Gate 3-DOMAIN: passed' \
  '  LAYER-GATE-DOMAIN: passed' \
  '- T-0002-003 development_layer: application' \
  '  depends_on: LAYER-GATE-DOMAIN' '  LAYER-GATE-APPLICATION: passed'
l2_list="$(write_list l2 src/notification.go src/notification_test.go \
  "$change_dir/change.md" "$change_dir/delta.md" "$change_dir/design.md" "$change_dir/tasks.md")"
assert_status 0 'L2 accepts standard four-file profile without routing or traceability file' "$l2_list" --risk L2
cp "$project_root/$change_dir/tasks.md" "$tmp_dir/application-first-tasks.md"
write_file "$change_dir/tasks.md" \
  '- T-0002-001 development_layer: domain' \
  '- T-0002-002 development_layer: application'
assert_status 1 'rejects Domain before affected Application RED' "$l2_list" --risk L2
write_file "$change_dir/tasks.md" '- T-0002-001 development_layer: verification'
assert_status 1 'rejects affected Application without its RED task' "$l2_list" --risk L2
write_file "$change_dir/tasks.md" \
  '- T-0002-001 development_layer: application' \
  '- T-0002-002 development_layer: infrastructure' \
  '- T-0002-003 development_layer: domain'
assert_status 1 'rejects Domain work after outer production starts' "$l2_list" --risk L2
cp "$project_root/$change_dir/design.md" "$tmp_dir/both-layers-design.md"
sed 's/application: affected/application: not_affected/' "$tmp_dir/both-layers-design.md" > "$project_root/$change_dir/design.md"
write_file "$change_dir/tasks.md" '- T-0002-001 development_layer: domain'
assert_status 0 'accepts Domain-only work with unaffected Application' "$l2_list" --risk L2
cp "$tmp_dir/both-layers-design.md" "$project_root/$change_dir/design.md"
sed 's/domain: affected/domain: not_affected/' "$tmp_dir/both-layers-design.md" > "$project_root/$change_dir/design.md"
printf '\ndomain_not_affected_reason: existing retry policy is sufficient\n' >> "$project_root/$change_dir/design.md"
write_file "$change_dir/tasks.md" '- T-0002-001 development_layer: application'
assert_status 0 'accepts Application-only work without invented Domain tasks' "$l2_list" --risk L2
cp "$tmp_dir/both-layers-design.md" "$project_root/$change_dir/design.md"
cp "$tmp_dir/application-first-tasks.md" "$project_root/$change_dir/tasks.md"
l2_missing_delta="$(write_list l2-missing src/notification.go src/notification_test.go \
  "$change_dir/change.md" "$change_dir/design.md" "$change_dir/tasks.md")"
assert_status 1 'L2 rejects missing delta' "$l2_missing_delta" --risk L2

critical_dir='specs/changes/active/CHG-0003-tenant-policy'
mkdir -p "$project_root/$critical_dir/handoffs"
for artifact in change.md delta.md design.md tasks.md; do
  cp "$project_root/$change_dir/$artifact" "$project_root/$critical_dir/$artifact"
done
write_file "$critical_dir/traceability.yaml" 'requirements:' '  - id: REQ-tenant-001'
write_file "$critical_dir/verification.md" '# Verification' 'validation_status: passed'
write_file "$critical_dir/security-review.md" '# Security Review' 'status: passed'
write_file "$critical_dir/rollout.md" '# Rollout And Rollback'
write_file "$critical_dir/mutation-report.md" '# Mutation Report'
write_file "$critical_dir/critical-e2e.md" '# Critical E2E'
write_file "$critical_dir/handoffs/HANDOFF-0003-001.md" '# Independent Reviewer Handoff'
l3_list="$(write_list l3 src/notification.go src/notification_test.go \
  "$critical_dir/change.md" "$critical_dir/delta.md" "$critical_dir/design.md" "$critical_dir/tasks.md" \
  "$critical_dir/traceability.yaml" "$critical_dir/verification.md" "$critical_dir/security-review.md" \
  "$critical_dir/rollout.md" "$critical_dir/mutation-report.md" "$critical_dir/critical-e2e.md" \
  "$critical_dir/handoffs/HANDOFF-0003-001.md")"
assert_status 0 'L3 accepts governed evidence profile' "$l3_list" --risk L3

source "$script_dir/lib/validate-sdd-archive-compact-cases.sh"
test_archived_compact_change

[[ "$failed" -eq 0 ]]
