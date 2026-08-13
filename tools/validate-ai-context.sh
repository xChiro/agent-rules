#!/usr/bin/env bash
set -euo pipefail

root="$(pwd)"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target_snapshot=""
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --root)
      [[ -n "${2:-}" ]] || { echo "FAIL: --root requires a path" >&2; exit 2; }
      root="$2"
      shift 2
      ;;
    --snapshot)
      [[ -n "${2:-}" ]] || { echo "FAIL: --snapshot requires an ID or path" >&2; exit 2; }
      target_snapshot="$2"
      shift 2
      ;;
    *)
      echo "Usage: validate-ai-context.sh [--root PATH] [--snapshot ID_OR_PATH]" >&2
      exit 2
      ;;
  esac
done

context_root="$root/specs/context"
snapshot_root="$context_root/ai-snapshots"
index_file="$snapshot_root/index.md"
failed=0
target_seen=0
records="$(mktemp "${TMPDIR:-/tmp}/ai-context-records.XXXXXX")"
trap 'rm -f "$records"' EXIT
fail() {
  echo "FAIL: $*" >&2
  failed=1
}

metadata_value() {
  local key="$1" file="$2"
  awk -v key="$key" '
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    index($0, key ":") == 1 {
      value=$0; sub(/^[^:]+:[[:space:]]*/, "", value); print value; exit
    }
  ' "$file"
}
if [[ ! -d "$context_root" || ! -d "$snapshot_root" ]]; then
  if [[ -n "$target_snapshot" || -f "$context_root/README.md" || -f "$root/docs/AI-CONTEXT.md" ]]; then
    echo "FAIL: existing/requested AI context requires specs/context/ai-snapshots" >&2
    exit 1
  fi
  echo "PASS: context_scope none; specs/context/ai-snapshots is absent"
  exit 0
fi

[[ -f "$context_root/README.md" ]] || fail "missing specs/context/README.md"
[[ -f "$index_file" ]] || fail "missing snapshot index: $index_file"

required_keys=(
  snapshot_id snapshot_title artifact_id artifact_title capability_id capability_title
  status spec_path archived_change_path captured_at source_revision supersedes superseded_by
)
legacy_pattern='^(completed_path|completed_spec|completed_spec_path|final validation evidence_id|final validation evidence_title|generated|date|source_commit):'

while IFS= read -r snapshot; do
  [[ "$(sed -n '1p' "$snapshot")" == "---" ]] || fail "$snapshot has no YAML frontmatter"
  lines="$(wc -l < "$snapshot" | tr -d ' ')"
  [[ "$lines" -lt 150 ]] || fail "$snapshot has $lines lines; limit is <150"

  for key in "${required_keys[@]}"; do
    [[ -n "$(metadata_value "$key" "$snapshot")" ]] || fail "$snapshot is missing $key"
  done

  if awk 'NR == 1 { next } $0 == "---" { exit } { print }' "$snapshot" | rg -q "$legacy_pattern"; then
    fail "$snapshot contains legacy context metadata"
  fi
  rg -q '(^|[^A-Z])TBD([^A-Z]|$)' "$snapshot" && fail "$snapshot contains TBD"
  rg -q '<[^>]+>' "$snapshot" && fail "$snapshot contains unresolved template placeholders"

  snapshot_id="$(metadata_value snapshot_id "$snapshot")"
  feature_id="$(metadata_value capability_id "$snapshot")"
  status="$(metadata_value status "$snapshot")"
  spec_path="$(metadata_value spec_path "$snapshot")"
  captured_at="$(metadata_value captured_at "$snapshot")"
  supersedes="$(metadata_value supersedes "$snapshot")"
  superseded_by="$(metadata_value superseded_by "$snapshot")"
  spec_status=""
  [[ "$status" == "current" || "$status" == "superseded" ]] \
    || fail "$snapshot has non-final status $status"
  [[ "$captured_at" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] \
    || fail "$snapshot captured_at is not YYYY-MM-DD: $captured_at"
  archived_change_path="$(metadata_value archived_change_path "$snapshot")"
  [[ -f "$root/$spec_path" ]] || fail "$snapshot spec_path does not resolve: $spec_path"
  [[ -d "$root/$archived_change_path" ]] || fail "$snapshot archived_change_path does not resolve: $archived_change_path"
  if [[ -f "$root/$spec_path" && "$status" != "superseded" ]]; then
    spec_status="$(metadata_value status "$root/$spec_path")"
    if [[ -n "$spec_status" && "$status" != "$spec_status" ]]; then
      fail "$snapshot status $status disagrees with $spec_path/spec.md status $spec_status"
    fi
  fi

  if [[ -n "$target_snapshot" ]] && {
    [[ "$target_snapshot" == "$snapshot_id" ]] ||
    [[ "$target_snapshot" == "$(basename "$snapshot")" ]] ||
    [[ "$target_snapshot" == "$snapshot" ]] ||
    [[ "$root/$target_snapshot" == "$snapshot" ]];
  }; then
    target_seen=1
    [[ "$status" == "current" ]] \
      || fail "$snapshot cannot pass the final gate with status $status"
    [[ "$spec_path" == specs/capabilities/*/spec.md ]] \
      || fail "$snapshot final spec_path must be a stable canonical capability path: $spec_path"
    [[ "$spec_status" == "current" ]] \
      || fail "$snapshot owning canonical spec must declare current status"
    for heading in Outcome Contract "Architecture And Ownership" Verification "Residual Risk And Resume"; do
      rg -Fq "## $heading" "$snapshot" || fail "$snapshot is missing final-gate section: $heading"
    done
  fi
  if [[ -f "$index_file" ]]; then
    index_rows="$(rg -c "^\\| ${snapshot_id} \\|" "$index_file" || true)"
    [[ "$index_rows" == "1" ]] || fail "$snapshot_id must have exactly one index row; found ${index_rows:-0}"
    snapshot_links="$( { rg -F -o "$(basename "$snapshot")" "$index_file" || true; } | wc -l | tr -d ' ')"
    [[ "$snapshot_links" == "1" ]] \
      || fail "$(basename "$snapshot") must be linked exactly once; found $snapshot_links"
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$snapshot_id" "$feature_id" "$status" "$snapshot" "$supersedes" "$superseded_by" >> "$records"
done < <(find "$snapshot_root" -maxdepth 1 -type f -name '*.md' ! -name index.md | sort)

while IFS= read -r supersession_error; do
  fail "$supersession_error"
done < <(awk -f "$script_dir/lib/validate-ai-context-records.awk" "$records")
[[ -z "$target_snapshot" || "$target_seen" -eq 1 ]] \
  || fail "final-gate snapshot was not found: $target_snapshot"

for markdown in "$context_root/README.md" "$index_file"; do
  [[ -f "$markdown" ]] || continue
  lines="$(wc -l < "$markdown" | tr -d ' ')"
  [[ "$lines" -lt 150 ]] || fail "$markdown has $lines lines; limit is <150"
  markdown_dir="$(dirname "$markdown")"
  while IFS= read -r link; do
    target="${link%%#*}"
    [[ -e "$markdown_dir/$target" ]] || fail "$markdown has broken relative link $link"
  done < <(perl -ne 'while (/\]\((\.\.?\/[^)#]+)(?:#[^)]*)?\)/g) { print "$1\n" }' "$markdown")
done
[[ "$failed" -eq 0 ]] || exit 1

[[ -n "$target_snapshot" ]] \
  && echo "PASS: final AI context snapshot gate for $target_snapshot" \
  || echo "PASS: AI context entry point, snapshots, index, metadata, links, paths, and size limits"
