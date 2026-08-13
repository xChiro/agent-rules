#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: migrate-hbk-web-app-specs.sh --root PATH [--apply]

One-time migration of the HBK web app from legacy specs/features folders to
canonical capability specs plus stable active/archive change paths. The default
is a read-only dry run.
EOF
}

project_root=""
apply=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --root) project_root="${2:?--root requires a path}"; shift 2 ;;
    --apply) apply=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -n "$project_root" && -d "$project_root/specs/features" ]] || {
  echo "Expected a project containing specs/features: ${project_root:-missing}" >&2
  exit 1
}
project_root="$(cd "$project_root" && pwd)"
cd "$project_root"

classify_capability() {
  local name="$1"
  case "$name" in
    *test-coverage*|*ui-components-tests*|*inventory-modules-tests*) echo not_affected ;;
    *navigation*|*nav-*|*sidebar*|*header-button*|*user-menu*|*language-toggle*|*font-size*|*layout-component*|*external-tools*) echo application-shell ;;
    *common-select*|*section-header*|*radar-chart*|*hbk-card*|*resizable-table*|*clearable-form*|*standardize-hbk-table*|*quantity-comma*|*radar-component-card*|*grade-a-badge*|*unified-mobile-filter*) echo design-system ;;
    *requisition*|*contracts*) echo requisitions ;;
    *notification*) echo notifications ;;
    *loot-distribution*) echo loot-distribution ;;
    *inventory*) echo inventory ;;
    *vehicle-finder*|*vehicle-details*) echo vehicle-catalog ;;
    *component-finder*|*component-details*|*component-default*|*shield*|*missile*|*damage-alpha*|*cooler*) echo component-catalog ;;
    *blueprint*) echo blueprints ;;
    *wikelo*) echo wikelo-exchange ;;
    *mission*) echo missions ;;
    *executive-hangar*) echo executive-hangar ;;
    *mineral*) echo mineral-catalog ;;
    *auth*) echo authentication ;;
    *unified-endpoint-cache*|*sc-tools-api-client*|*tools-default-search-cache*|*mining-api*) echo api-platform ;;
    *) echo UNMAPPED ;;
  esac
}

capability_title() {
  case "$1" in
    api-platform) echo "API and client data platform" ;;
    application-shell) echo "Application shell and navigation" ;;
    blueprints) echo "Blueprint catalog" ;;
    component-catalog) echo "Component catalog" ;;
    design-system) echo "HBK design system" ;;
    executive-hangar) echo "Executive Hangar" ;;
    inventory) echo "Inventory management" ;;
    mineral-catalog) echo "Mineral catalog" ;;
    missions) echo "Mission discovery" ;;
    notifications) echo "Member notifications" ;;
    requisitions) echo "Requisition management" ;;
    vehicle-catalog) echo "Vehicle catalog" ;;
    wikelo-exchange) echo "Wikelo exchange catalog" ;;
    *) return 1 ;;
  esac
}

capability_purpose() {
  case "$1" in
    api-platform) echo "Provide stable client-side API, caching, validation, and search-data behavior shared by HBK tools." ;;
    application-shell) echo "Let members navigate HBK, understand their current location, and use account, language, and layout controls consistently." ;;
    blueprints) echo "Let members browse blueprint results and understand blueprint details, sources, filters, and pagination." ;;
    component-catalog) echo "Let members search ship components and inspect category-aware statistics and component details." ;;
    design-system) echo "Provide reusable, accessible HBK controls and presentation primitives with consistent desktop and mobile behavior." ;;
    executive-hangar) echo "Present and administer the Executive Hangar schedule and status using a consistent shared timeline." ;;
    inventory) echo "Let members filter and operate personal and organization inventory across desktop and mobile layouts." ;;
    mineral-catalog) echo "Let members search the mineral catalog and inspect mineral details with predictable category filtering." ;;
    missions) echo "Let members discover missions, filter results, and open mission details across responsive layouts." ;;
    notifications) echo "Inform members about relevant HBK events and keep notification summaries current." ;;
    requisitions) echo "Let members find and inspect requisitions with clear filters and visual hierarchy." ;;
    vehicle-catalog) echo "Let members search vehicles and inspect vehicle statistics, loadouts, and reference data." ;;
    wikelo-exchange) echo "Let members search and inspect Wikelo exchanges across responsive layouts." ;;
    *) return 1 ;;
  esac
}

strip_status_suffix() {
  printf '%s\n' "$1" | sed -E 's/-(verified|superseded|proposed|active|implemented|approved|draft|retired)$//'
}

human_title() {
  printf '%s\n' "$1" \
    | sed -E 's/^[0-9]+-//; s/-/ /g' \
    | awk '{ $1=toupper(substr($1,1,1)) substr($1,2); print }'
}

tmp_map="$(mktemp /tmp/hbk-web-spec-migration.XXXXXX)"
trap 'rm -f "$tmp_map"' EXIT

while IFS= read -r source; do
  base="${source##*/}"
  file_count="$(find "$source" -type f -size +0c | wc -l | tr -d ' ')"
  if [[ "$file_count" -eq 0 ]]; then
    stem="$(strip_status_suffix "$base")"
    destination="specs/changes/archive/2026/legacy-spec-catalog-migration/empty-dossiers/$stem"
    printf '%s\t%s\tnot_affected\tempty\t%s\n' "$source" "$destination" "$base" >> "$tmp_map"
    continue
  fi

  capability="$(classify_capability "$base")"
  [[ "$capability" != UNMAPPED ]] || {
    echo "No capability mapping for $source" >&2
    exit 1
  }

  stem="$(strip_status_suffix "$base")"
  case "$base" in
    *-verified) disposition=current; destination="specs/changes/archive/2026/$stem" ;;
    *-superseded) disposition=superseded; destination="specs/changes/archive/2026/$stem" ;;
    *) disposition=active; destination="specs/changes/active/$stem" ;;
  esac
  [[ ! -e "$destination" ]] || {
    echo "Migration collision: $destination" >&2
    exit 1
  }
  printf '%s\t%s\t%s\t%s\t%s\n' "$source" "$destination" "$capability" "$disposition" "$base" >> "$tmp_map"
done < <(find specs/features -mindepth 1 -maxdepth 1 -type d | sort)

printf '%s\n' "HBK web app canonical spec migration"
printf '  archived current: %s\n' "$(awk -F '\t' '$4=="current"{n++} END{print n+0}' "$tmp_map")"
printf '  archived superseded: %s\n' "$(awk -F '\t' '$4=="superseded"{n++} END{print n+0}' "$tmp_map")"
printf '  active: %s\n' "$(awk -F '\t' '$4=="active"{n++} END{print n+0}' "$tmp_map")"
printf '  canonical capabilities: %s\n' "$(awk -F '\t' '$3!="not_affected" && $4=="current"{print $3}' "$tmp_map" | sort -u | wc -l | tr -d ' ')"

if [[ "$apply" -eq 0 ]]; then
  awk -F '\t' '{printf "  %s -> %s [%s, %s]\n", $1, $2, $3, $4}' "$tmp_map"
  echo "Dry run only. Re-run with --apply after reviewing the mapping."
  exit 0
fi

mkdir -p specs/capabilities specs/changes/active specs/changes/archive/2026

while IFS=$'\t' read -r source destination capability disposition original; do
  mkdir -p "$(dirname "$destination")"
  mv "$source" "$destination"
done < "$tmp_map"

# Import open legacy dossiers into the required L2/L3 filenames while retaining
# their evidence. The old spec becomes an explicit ADDED delta; canonical truth
# remains unchanged until each proposal is verified and consolidated.
while IFS=$'\t' read -r source destination capability disposition original; do
  [[ "$disposition" == active ]] || continue
  change_id="$(basename "$destination")"
  risk=L2
  [[ "$change_id" == 104-* ]] && risk=L3
  canonical_action=modify
  canonical_path="specs/capabilities/$capability/spec.md"
  if [[ "$capability" == not_affected ]]; then
    canonical_action=not_affected
    canonical_path=not_applicable
  fi

  [[ ! -f "$destination/change-summary.md" || -e "$destination/change.md" ]] \
    || mv "$destination/change-summary.md" "$destination/change.md"
  [[ ! -f "$destination/plan.md" || -e "$destination/design.md" ]] \
    || mv "$destination/plan.md" "$destination/design.md"

  # Legacy Gherkin is preserved as historical evidence, not advertised as a
  # current executable BDD contract. Current observable behavior lives in the
  # imported delta until the change receives a fresh review.
  if [[ -f "$destination/acceptance.feature" ]]; then
    mkdir -p "$destination/legacy-evidence"
    mv "$destination/acceptance.feature" "$destination/legacy-evidence/acceptance.feature.txt"
    while IFS= read -r reference_file; do
      LEGACY_ACCEPTANCE='acceptance.feature' IMPORTED_ACCEPTANCE='legacy-evidence/acceptance.feature.txt' \
        perl -0pi -e 's#\Q$ENV{LEGACY_ACCEPTANCE}\E#$ENV{IMPORTED_ACCEPTANCE}#g' "$reference_file"
    done < <(rg -l -F 'acceptance.feature' "$destination" 2>/dev/null || true)
  fi

  if [[ -f "$destination/change.md" ]]; then
    imported="$(mktemp /tmp/hbk-web-change.XXXXXX)"
    {
      printf '%s\n' '---'
      printf 'change_id: %s\n' "$change_id"
      printf 'status: active\n'
      printf 'risk: %s\n' "$risk"
      printf 'canonical_action: %s\n' "$canonical_action"
      printf 'canonical_path: %s\n' "$canonical_path"
      printf 'execution_mode: sequential\n'
      printf 'primary_workflow: WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW\n'
      printf 'migrated_from: specs/features/%s/\n' "$original"
      printf 'updated: 2026-08-13\n'
      printf '%s\n\n' '---'
      printf '# Imported active change: %s\n\n' "$(human_title "$change_id")"
      printf '> The content below is preserved from the legacy change summary.\n\n'
      sed -n '1,$p' "$destination/change.md"
    } > "$imported"
    mv "$imported" "$destination/change.md"
  fi

  if [[ ! -f "$destination/delta.md" ]]; then
    {
      printf '%s\n' '---'
      printf 'change_id: %s\n' "$change_id"
      printf 'artifact: canonical_delta\n'
      printf 'canonical_path: %s\n' "$canonical_path"
      printf 'updated: 2026-08-13\n'
      printf '%s\n\n' '---'
      printf '# Canonical delta: %s\n\n' "$(human_title "$change_id")"
      if [[ "$capability" == not_affected ]]; then
        printf 'canonical_scope: not_affected\n\n'
        printf 'This change improves executable test evidence without changing product behavior.\n'
      else
        printf '## ADDED\n\n'
        printf '### REQ-%s-%s — %s\n\n' "$capability" "$change_id" "$(human_title "$change_id")"
        if [[ -f "$destination/spec.md" ]]; then
          printf '> Imported proposal. The original specification follows and remains subject to verification.\n\n'
          sed -n '1,$p' "$destination/spec.md"
        else
          printf 'Preserve the observable behavior defined by this imported legacy proposal.\n'
        fi
      fi
    } > "$destination/delta.md"
  fi

  if [[ "$risk" == L3 && ! -f "$destination/rollout.md" ]]; then
    {
      printf '%s\n' '---'
      printf 'change_id: %s\n' "$change_id"
      printf 'artifact: rollout\n'
      printf 'status: pending\n'
      printf 'updated: 2026-08-13\n'
      printf '%s\n\n' '---'
      printf '# Rollout and rollback\n\n'
      printf 'The existing implementation, verification, and rollback evidence remains authoritative. '
      printf 'Complete this file before consolidation with deployment sequence, observability, stop conditions, and rollback decision.\n'
    } > "$destination/rollout.md"
  fi
done < "$tmp_map"

# Preserve legacy snapshots as migration evidence instead of keeping a second
# current index tied to removed feature paths.
migration_dir="specs/changes/archive/2026/legacy-spec-catalog-migration"
mkdir -p "$migration_dir/legacy-context"
if [[ -d specs/context/ai-snapshots ]]; then
  mv specs/context/ai-snapshots "$migration_dir/legacy-context/ai-snapshots"
fi
if [[ -f specs/context/README.md ]]; then
  mv specs/context/README.md "$migration_dir/legacy-context/README.md"
fi
rmdir specs/context 2>/dev/null || true

{
  printf '# Legacy spec catalog migration\n\n'
  printf 'Migrated: 2026-08-13\n\n'
  printf 'This one-time documentation migration preserved every legacy feature dossier, '
  printf 'consolidated verified behavior into stable capability specs, retained open work under stable active paths, '
  printf 'and archived the prior AI-context index. No production behavior was changed.\n'
} > "$migration_dir/change.md"

{
  printf 'source\tdestination\tcapability\tdisposition\toriginal_folder\n'
  sed -n '1,$p' "$tmp_map"
} > "$migration_dir/migration-map.tsv"

# Rewrite exact repository-relative legacy paths wherever they were recorded.
while IFS=$'\t' read -r source destination capability disposition original; do
  while IFS= read -r file; do
    SOURCE_PATH="$source" DESTINATION_PATH="$destination" perl -0pi -e 's#\Q$ENV{SOURCE_PATH}\E#$ENV{DESTINATION_PATH}#g' "$file"
  done < <(rg -l -F "$source" specs --glob '!changes/archive/2026/legacy-spec-catalog-migration/migration-map.tsv' 2>/dev/null || true)
done < "$tmp_map"

capabilities="$(awk -F '\t' '$3!="not_affected" && $4=="current"{print $3}' "$tmp_map" | sort -u)"
for capability in $capabilities; do
  capability_dir="specs/capabilities/$capability"
  mkdir -p "$capability_dir"
  title="$(capability_title "$capability")"
  purpose="$(capability_purpose "$capability")"
  latest="$(awk -F '\t' -v c="$capability" '$3==c && $4=="current"{print $2}' "$tmp_map" | sort | tail -1)"
  latest="${latest#specs/changes/archive/2026/}"
  spec_tmp="$(mktemp /tmp/hbk-web-capability.XXXXXX)"
  {
    printf '%s\n' '---'
    printf 'capability_id: CAP-%s\n' "$capability"
    printf 'title: %s\n' "$title"
    printf 'status: current\n'
    printf 'created: 2026-08-13\n'
    printf 'updated: 2026-08-13\n'
    printf 'last_consolidated_change: %s\n' "$latest"
    printf '%s\n\n' '---'
    printf '# %s\n\n' "$title"
    printf '## Purpose\n\n%s\n\n' "$purpose"
    printf '## Actors and ownership\n\n'
    printf -- '- Primary actor: authenticated HBK member, with role-specific behavior where stated.\n'
    printf -- '- Product owner: HBK web application.\n'
    printf -- '- Scope: observable behavior previously approved through SDD; undocumented application behavior is not inferred by this migration.\n\n'
    printf '## Current requirements\n\n'
    requirement_number=0
    while IFS=$'\t' read -r source destination mapped_capability disposition original; do
      [[ "$mapped_capability" == "$capability" && "$disposition" == current ]] || continue
      requirement_number=$((requirement_number + 1))
      req="$(printf '%03d' "$requirement_number")"
      stem="$(basename "$destination")"
      display="$(human_title "$stem")"
      printf '### REQ-%s-%s — %s\n\n' "$capability" "$req" "$display"
      printf 'HBK Web App must preserve the verified behavior represented by this requirement.\n\n'
      acceptance="$destination/acceptance.feature"
      if [[ -f "$acceptance" ]]; then
        scenarios="$(rg -N '^[[:space:]]*Scenario( Outline)?:' "$acceptance" | sed -E 's/^[[:space:]]*Scenario( Outline)?:[[:space:]]*//' || true)"
        if [[ -n "$scenarios" ]]; then
          printf 'Observable scenarios:\n\n'
          while IFS= read -r scenario; do
            [[ -n "$scenario" ]] && printf -- '- %s\n' "$scenario"
          done <<< "$scenarios"
          printf '\n'
        fi
      fi
      printf 'Evidence: [%s](../../changes/archive/2026/%s/).\n\n' "$stem" "$stem"
    done < "$tmp_map"

    printf '## Active evolution\n\n'
    active_count=0
    while IFS=$'\t' read -r source destination mapped_capability disposition original; do
      [[ "$mapped_capability" == "$capability" && "$disposition" == active ]] || continue
      active_count=$((active_count + 1))
      stem="$(basename "$destination")"
      printf -- '- [%s](../../changes/active/%s/)\n' "$stem" "$stem"
    done < "$tmp_map"
    [[ "$active_count" -gt 0 ]] || printf 'No active governed change.\n'
    printf '\n## Provenance\n\n'
    printf 'Git and the archived change dossiers preserve the prior specifications, implementation evidence, and lifecycle history. '
    printf 'Future changes target this stable file through an active ADDED/MODIFIED/REMOVED delta.\n'
  } > "$spec_tmp"
  mv "$spec_tmp" "$capability_dir/spec.md"
done

{
  printf '# HBK Web App specification index\n\n'
  printf 'The index separates current capability truth from active and archived change evidence. '
  printf 'Legacy feature folders were migrated on 2026-08-13 without changing production behavior.\n\n'
  printf '## Current capabilities\n\n'
  printf '| Capability | Canonical spec | Latest consolidated change |\n'
  printf '| --- | --- | --- |\n'
  for capability in $capabilities; do
    title="$(capability_title "$capability")"
    latest="$(awk -F '\t' -v c="$capability" '$3==c && $4=="current"{print $2}' "$tmp_map" | sort | tail -1)"
    latest="${latest#specs/changes/archive/2026/}"
    printf '| CAP-%s — %s | [spec](./capabilities/%s/spec.md) | [%s](./changes/archive/2026/%s/) |\n' "$capability" "$title" "$capability" "$latest" "$latest"
  done
  printf '\n## Active changes\n\n'
  printf '| Change | Canonical target | Risk |\n'
  printf '| --- | --- | --- |\n'
  while IFS=$'\t' read -r source destination capability disposition original; do
    [[ "$disposition" == active ]] || continue
    stem="$(basename "$destination")"
    risk=L2
    [[ "$stem" == 104-* ]] && risk=L3
    if [[ "$capability" == not_affected ]]; then
      target='not_affected'
    else
      target="[CAP-$capability](./capabilities/$capability/spec.md)"
    fi
    printf '| [%s](./changes/active/%s/) | %s | %s |\n' "$stem" "$stem" "$target" "$risk"
  done < "$tmp_map"
  printf '\n## Migration evidence\n\n'
  printf -- '- [Legacy catalog migration](./changes/archive/2026/legacy-spec-catalog-migration/)\n'
  printf -- '- Verified and superseded dossiers are preserved under `specs/changes/archive/2026/`.\n'
  printf -- '- Test-coverage-only dossiers use `canonical_scope: not_affected`; they do not create artificial product capabilities.\n'
} > specs/index.md

rmdir specs/features 2>/dev/null || true
echo "Applied HBK web app canonical spec migration."
