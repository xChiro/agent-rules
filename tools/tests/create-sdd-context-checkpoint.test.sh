#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
tool="$repo_root/tools/create-sdd-context-checkpoint.sh"
change_dir="$repo_root/specs/changes/active/.context-checkpoint-test-$$"
state_file="$(mktemp "${TMPDIR:-/tmp}/context-state.XXXXXX")"
trap 'rm -rf "$change_dir"; rm -f "$state_file"' EXIT
mkdir -p "$change_dir"
printf '%s\n' '---' 'change_id: CHG-TEST' 'change_title: Test checkpoint' \
  'capability_id: CAP-test' 'capability_title: Test capability' '---' \
  '# Active change' > "$change_dir/change.md"
printf '%s\n' 'Completed work: none' 'Next action: run focused test' > "$state_file"

bash "$tool" \
  --spec "$change_dir" \
  --context-used 60 \
  --current-task T-TEST-001 \
  --current-task-title 'Prepare checkpoint' \
  --next-task T-TEST-002 \
  --next-task-title 'Run focused test' \
  --state-file "$state_file" \
  --checkpoint-id CHECKPOINT-TEST-001 >/dev/null

[[ -f "$change_dir/handoffs/context-checkpoints/CHECKPOINT-TEST-001.md" ]]
[[ -f "$change_dir/handoffs/latest-context-handoff.md" ]]
echo 'PASS: context checkpoint supports active risk-scaled changes'
