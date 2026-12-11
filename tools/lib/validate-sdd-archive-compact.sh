#!/usr/bin/env bash
# Archived compact L1 evidence validation, sourced by
# tools/validate-sdd-change.sh only inside the L1 production block.
# Uses the caller's globals: changed_files, changed_file_list, base_ref,
# fail, and compact_archive_evidence (initialized by the caller before
# check_compact_archives runs).

compact_field() {
  awk -v key="$2" 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { print value; exit } index($0, key ":") == 1 {value=$0; sub(/^[^:]+:[[:space:]]*/, "", value)}' "$1"
}

validate_compact_archive() {
  local manifest="$1"
  local dir="${manifest%/change.md}"
  local id="${dir##*/}"
  local field_value

  [[ ! -L "$manifest" ]] || { fail "compact archive $id must not use a symlink: $manifest"; return 1; }
  if [[ -d "$dir" && "$(cd -P -- "$dir" && pwd -P)" != "$(pwd -P)/$dir" ]]; then
    fail "compact archive $id must not use a symlink: $dir"
    return 1
  fi

  [[ -s "$manifest" ]] || { fail "missing compact archive manifest: $manifest"; return 1; }

  field_value="$(compact_field "$manifest" change_id)"
  [[ "$field_value" == "$id" ]] || { fail "compact archive $id change_id is '$field_value', expected '$id'"; return 1; }

  field_value="$(compact_field "$manifest" status)"
  [[ "$field_value" == "archived" ]] || { fail "compact archive $id status is '$field_value', expected archived"; return 1; }

  field_value="$(compact_field "$manifest" risk)"
  [[ "$field_value" == "L1" ]] || { fail "compact archive $id risk is '$field_value', expected L1"; return 1; }

  field_value="$(compact_field "$manifest" archive_path)"
  [[ "$field_value" == "$dir" || "$field_value" == "$dir/" ]] || { fail "compact archive $id archive_path is '$field_value', expected $dir"; return 1; }

  if [[ -e "specs/changes/active/$id" || -L "specs/changes/active/$id" ]]; then
    fail "compact archive $id has an active duplicate at specs/changes/active/$id"
    return 1
  fi

  field_value="$(compact_field "$manifest" canonical_action)"
  [[ "$field_value" == "not_affected" ]] || { fail "compact archive $id canonical_action is '$field_value', expected not_affected"; return 1; }

  field_value="$(compact_field "$manifest" canonical_scope)"
  [[ "$field_value" == "not_affected" ]] || { fail "compact archive $id canonical_scope is '$field_value', expected not_affected"; return 1; }

  field_value="$(compact_field "$manifest" validation_status)"
  [[ "$field_value" == "passed" ]] || { fail "compact archive $id validation_status is '$field_value', expected passed"; return 1; }

  field_value="$(compact_field "$manifest" verified_at)"
  [[ "$field_value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || { fail "compact archive $id verified_at is '$field_value', expected YYYY-MM-DD"; return 1; }

  field_value="$(compact_field "$manifest" source_revision)"
  [[ -n "$field_value" ]] || { fail "compact archive $id has empty source_revision"; return 1; }

  return 0
}

check_compact_archives() {
  local file
  for file in "${changed_files[@]}"; do
    [[ "$file" =~ ^specs/changes/archive/[0-9]{4}/[A-Za-z0-9][A-Za-z0-9_-]*/change\.md$ ]] || continue
    if [[ -z "$changed_file_list" || -n "$base_ref" ]] && git cat-file -e "${base_ref:-HEAD}:$file" 2>/dev/null; then
      continue
    fi
    if validate_compact_archive "$file"; then
      compact_archive_evidence=1
    fi
  done
  return 0
}
