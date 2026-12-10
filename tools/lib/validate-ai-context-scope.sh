#!/usr/bin/env bash
# AI-context snapshot scoping and document link checks (BUG-AICTX-TARGET).
# Sourced by tools/validate-ai-context.sh; uses its fail(), target_snapshot,
# root, context_root, snapshot_root, and index_file globals.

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

snapshot_matches() {
  local path="$1" id="$2"
  [[ "$target_snapshot" == "$id" || "$target_snapshot" == "${path##*/}" \
    || "$target_snapshot" == "$path" || "$root/$target_snapshot" == "$path" ]]
}

snapshot_paths() {
  find "$snapshot_root" -maxdepth 1 -type f -name '*.md' ! -name index.md | sort
}

select_snapshot_paths() {
  local paths="$1" rows matched_path="" match_count=0 path id rc
  rows="$(mktemp "${TMPDIR:-/tmp}/ai-context-scope.XXXXXX")"
  while IFS= read -r path; do
    [[ -n "$path" ]] || continue
    id="$(metadata_value snapshot_id "$path")"
    if snapshot_matches "$path" "$id"; then
      match_count=$((match_count + 1))
      matched_path="$path"
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$path" "$id" \
      "$(metadata_value capability_id "$path")" \
      "$(metadata_value supersedes "$path")" \
      "$(metadata_value superseded_by "$path")" >> "$rows"
  done <<< "$paths"
  if [[ $match_count -eq 0 ]]; then
    rm -f "$rows"
    echo "FAIL: final-gate snapshot was not found: $target_snapshot" >&2
    return 1
  fi
  if [[ $match_count -gt 1 ]]; then
    rm -f "$rows"
    echo "FAIL: ambiguous snapshot target '$target_snapshot' matches $match_count snapshots" >&2
    return 1
  fi
  rc=0
  awk -v seed="$matched_path" '
    BEGIN { FS = "\t" }
    { n++; path[n]=$1; id[n]=$2; cap[n]=$3; sup[n]=$4; sby[n]=$5 }
    END {
      for (i = 1; i <= n; i++) if (path[i] == seed) { seed_cap = cap[i]; break }
      for (i = 1; i <= n; i++)
        if (path[i] == seed || (seed_cap != "" && cap[i] == seed_cap)) sel[i] = 1
      changed = 1
      while (changed) {
        changed = 0
        for (i = 1; i <= n; i++) if (sel[i])
          for (j = 1; j <= n; j++) if (!sel[j] && id[j] != "")
            if ((id[i] != "" && id[j] == id[i]) ||
                (sup[i] != "" && sup[i] != "none" && id[j] == sup[i]) ||
                (sby[i] != "" && sby[i] != "none" && id[j] == sby[i]) ||
                (sup[j] != "" && sup[j] != "none" && sup[j] == id[i]) ||
                (sby[j] != "" && sby[j] != "none" && sby[j] == id[i])) {
              sel[j] = 1; changed = 1
            }
      }
      for (i = 1; i <= n; i++) if (sel[i]) print path[i]
    }
  ' "$rows" || rc=$?
  rm -f "$rows"
  return "$rc"
}

resolve_doc_links() {
  local markdown="$1" markdown_dir link target
  markdown_dir="$(dirname "$markdown")"
  while IFS= read -r link; do
    target="${link%%#*}"
    [[ -e "$markdown_dir/$target" ]] || fail "$markdown has broken relative link $link"
  done < <(perl -ne 'while (/\]\((\.\.?\/[^)#]+)(?:#[^)]*)?\)/g) { print "$1\n" }' "$markdown")
}

check_context_document_links() {
  local paths="$1" markdown lines snap base sid cap link target index_dir patterns
  for markdown in "$context_root/README.md" "$index_file"; do
    [[ -f "$markdown" ]] || continue
    lines="$(wc -l < "$markdown" | tr -d ' ')"
    [[ "$lines" -lt 150 ]] || fail "$markdown has $lines lines; limit is <150"
  done
  [[ -f "$context_root/README.md" ]] && resolve_doc_links "$context_root/README.md"
  if [[ -z "$target_snapshot" ]]; then
    [[ -f "$index_file" ]] && resolve_doc_links "$index_file"
    return 0
  fi
  patterns="$(mktemp "${TMPDIR:-/tmp}/ai-context-index-patterns.XXXXXX")"
  while IFS= read -r snap; do
    [[ -n "$snap" ]] || continue
    resolve_doc_links "$snap"
    base="${snap##*/}"
    sid="$(metadata_value snapshot_id "$snap")"
    cap="$(metadata_value capability_id "$snap")"
    [[ -n "$sid" ]] && printf '| %s |\n' "$sid" >> "$patterns"
    [[ -n "$cap" ]] && printf '| %s |\n' "$cap" >> "$patterns"
    printf '](./%s)\n](%s)\n](./%s#\n](%s#\n' "$base" "$base" "$base" "$base" >> "$patterns"
    [[ -f "$index_file" ]] || continue
    awk -F '|' -v id="$sid" '$1 == "" && $2 == " " id " " {print}' "$index_file" \
      | grep -F -- "](./${base})" >/dev/null \
      || fail "$snap must be linked from its own index row as ](./${base})"
  done <<< "$paths"
  if [[ -f "$index_file" ]]; then
    index_dir="$(dirname "$index_file")"
    while IFS= read -r link; do
      target="${link%%#*}"
      [[ -e "$index_dir/$target" ]] || fail "$index_file has broken relative link $link"
    done < <((grep -F -f "$patterns" "$index_file" || true) | perl -ne 'while (/\]\((\.\.?\/[^)#]+)(?:#[^)]*)?\)/g) { print "$1\n" }')
  fi
  rm -f "$patterns"
}
