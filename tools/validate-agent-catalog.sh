#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="${AGENT_CATALOG_ROOT:-$(cd "$script_dir/.." && pwd)}"
catalog_failed=0
catalog_ids=()
skill_names=()

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  catalog_failed=1
}

to_constant() {
  printf '%s' "$1" | tr '[:lower:]-' '[:upper:]_'
}

metadata_value() {
  local metadata_key="$1" catalog_file="$2"
  awk -v key="$metadata_key" '
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    index($0, key ":") == 1 {
      value = $0; sub(/^[^:]+:[[:space:]]*/, "", value); print value; exit
    }
  ' "$catalog_file"
}

validate_frontmatter() {
  local catalog_file="$1"
  [[ "$(sed -n '1p' "$catalog_file")" == '---' ]] || fail "$catalog_file does not start with YAML frontmatter"
  awk 'NR > 1 && $0 == "---" { found=1; exit } END { exit !found }' "$catalog_file" || fail "$catalog_file has no closing frontmatter delimiter"
  [[ -n "$(metadata_value description "$catalog_file")" ]] || fail "$catalog_file has no frontmatter description"
  rg -q '^# [^#]' "$catalog_file" || fail "$catalog_file has no human-readable H1 title"
}

validate_rule() {
  local catalog_file="$1" file_name stem expected_id actual_id trigger
  file_name="${catalog_file##*/}"
  stem="${file_name%.md}"
  expected_id="RULE-$(to_constant "$stem")"
  validate_frontmatter "$catalog_file"
  actual_id="$(metadata_value rule_id "$catalog_file")"
  trigger="$(metadata_value trigger "$catalog_file")"
  [[ "$actual_id" == "$expected_id" ]] || fail "$catalog_file expected rule_id $expected_id, found ${actual_id:-missing}"
  [[ "$trigger" == 'always_on' || "$trigger" == 'model_decision' ]] || fail "$catalog_file has invalid rule trigger ${trigger:-missing}"
  catalog_ids+=("$actual_id")
}

validate_workflow() {
  local catalog_file="$1" file_name stem expected_id actual_id trigger
  file_name="${catalog_file##*/}"
  stem="${file_name%.workflow.md}"
  expected_id="WORKFLOW-$(to_constant "$stem")_WORKFLOW"
  validate_frontmatter "$catalog_file"
  actual_id="$(metadata_value workflow_id "$catalog_file")"
  trigger="$(metadata_value trigger "$catalog_file")"
  [[ "$actual_id" == "$expected_id" ]] || fail "$catalog_file expected workflow_id $expected_id, found ${actual_id:-missing}"
  [[ "$trigger" == 'manual' || "$trigger" == 'model_decision' || "$trigger" == 'automatic' ]] || fail "$catalog_file has invalid workflow trigger ${trigger:-missing}"
  catalog_ids+=("$actual_id")
}

validate_skill() {
  local catalog_file="$1" file_name stem expected_id expected_name actual_id actual_name trigger
  file_name="${catalog_file##*/}"
  stem="${file_name%.md}"
  expected_id="SKILL-$(to_constant "$stem")"
  expected_name="${file_name%-skill.md}"
  validate_frontmatter "$catalog_file"
  actual_id="$(metadata_value skill_id "$catalog_file")"
  actual_name="$(metadata_value name "$catalog_file")"
  trigger="$(metadata_value trigger "$catalog_file")"
  [[ "$actual_id" == "$expected_id" ]] || fail "$catalog_file expected skill_id $expected_id, found ${actual_id:-missing}"
  [[ "$actual_name" == "$expected_name" ]] || fail "$catalog_file expected name $expected_name, found ${actual_name:-missing}"
  [[ "$trigger" == 'always_on' || "$trigger" == 'model_decision' ]] || fail "$catalog_file has invalid skill trigger ${trigger:-missing}"
  catalog_ids+=("$actual_id")
  skill_names+=("$actual_name")
}

while IFS= read -r catalog_file; do
  validate_rule "$catalog_file"
done < <(find "$repo_root/common/rules" "$repo_root/languages" -type f -path '*/rules/*.md' | sort)

while IFS= read -r catalog_file; do
  validate_workflow "$catalog_file"
done < <(find "$repo_root/common/workflows" "$repo_root/languages" -type f -name '*.workflow.md' | sort)

while IFS= read -r catalog_file; do
  validate_skill "$catalog_file"
done < <(find "$repo_root/common/skills" "$repo_root/languages" -type f -path '*/skills/*.md' | sort)

duplicate_ids="$(printf '%s\n' "${catalog_ids[@]}" | sort | uniq -d)"
[[ -z "$duplicate_ids" ]] || fail "duplicate catalog IDs: $duplicate_ids"
duplicate_skill_names="$(printf '%s\n' "${skill_names[@]}" | sort | uniq -d)"
[[ -z "$duplicate_skill_names" ]] || fail "duplicate skill names: $duplicate_skill_names"
validate_id_references() {
  local label="$1"
  local reference_pattern="$2"
  local metadata_key="$3"
  local undefined_ids

  undefined_ids="$(comm -23 \
    <(rg -o --no-filename -P "$reference_pattern" "$repo_root/README.md" "$repo_root/common" "$repo_root/languages" "$repo_root/tools/windsurf/global-rules.md" | sort -u) \
    <(rg -o --no-filename "^${metadata_key}:[[:space:]]*[A-Z]+-[A-Z0-9_]+" "$repo_root/common" "$repo_root/languages" | sed -E "s/^${metadata_key}:[[:space:]]*//" | sort -u))"
  [[ -z "$undefined_ids" ]] || fail "undefined $label ID references: $undefined_ids"
}
validate_id_references rule '(?<![A-Z0-9_-])RULE-[A-Z0-9]+(?:_[A-Z0-9]+)+(?![A-Z0-9_-])' rule_id
validate_id_references workflow '(?<![A-Z0-9_-])WORKFLOW-[A-Z0-9]+(?:_[A-Z0-9]+)+_WORKFLOW(?![A-Z0-9_-])' workflow_id
validate_id_references skill '(?<![A-Z0-9_-])SKILL-[A-Z0-9]+(?:_[A-Z0-9]+)+_SKILL(?![A-Z0-9_-])' skill_id
undefined_catalog_files="$(comm -23 \
  <(rg -o --no-filename -P '\x60(?:common|go|csharp|react|web)-[^\x60 ]+\.md\x60' "$repo_root/README.md" "$repo_root/common" "$repo_root/languages" "$repo_root/tools/windsurf/global-rules.md" | sed 's/^.//; s/.$//' | sort -u) \
  <(find "$repo_root/common" "$repo_root/languages" -type f -name '*.md' -exec basename {} \; | sort -u))"
[[ -z "$undefined_catalog_files" ]] || fail "undefined catalog filename references: $undefined_catalog_files"
while IFS= read -r markdown_file; do
  markdown_dir="$(dirname "$markdown_file")"
  while IFS= read -r raw_link; do
    relative_link="${raw_link#<}"
    relative_link="${relative_link%>}"
    relative_link="${relative_link%%#*}"
    [[ -e "$markdown_dir/$relative_link" ]] || fail "$markdown_file has broken relative link $raw_link"
  done < <(perl -ne 'while (/\]\(((?:<)?\.\.?\/[^)#]+(?:>)?)(?:#[^)]*)?\)/g) { print "$1\n" }' "$markdown_file")
done < <(find "$repo_root" -type f -name '*.md' ! -path '*/.git/*' | sort)

always_on_lines=0
while IFS= read -r always_on_file; do
  file_lines="$(wc -l < "$always_on_file" | tr -d ' ')"
  always_on_lines=$((always_on_lines + file_lines))
done < <(rg -l '^trigger: always_on$' "$repo_root/common" "$repo_root/languages")
[[ "$always_on_lines" -le 2500 ]] || fail "always_on catalog footprint is $always_on_lines lines; limit is 2500"
global_rule_bytes="$(wc -c < "$repo_root/tools/windsurf/global-rules.md" | tr -d ' ')"
[[ "$global_rule_bytes" -le 6000 ]] || fail "global-rules.md is $global_rule_bytes bytes; limit is 6000"
if rg -n -P '^(?:description|globs): (?!".*"$)' "$repo_root/common" "$repo_root/languages" >/dev/null; then
  fail 'description and globs frontmatter values must be quoted YAML strings'
fi
if rg -n '≤150|150 lines or less|exceed 150' "$repo_root/common" "$repo_root/languages" >/dev/null; then
  fail 'file-size wording conflicts with the canonical <150 physical-line limit'
fi

if rg -n -P 'Gate[ _-]?4|GATE[ _-]?4|Gates?\s*1\s*[–—-]\s*4|WORKFLOW-COMMON_SDD_COMPLETE_SPEC_WORKFLOW|common-sdd-complete-spec\.workflow\.md' \
  "$repo_root/README.md" "$repo_root/common" "$repo_root/languages" "$repo_root/tools/windsurf/global-rules.md" >/dev/null; then
  fail 'legacy completion lifecycle conflicts with stable-path final validation'
fi

cleanup_gate="$repo_root/common/workflows/common-sdd-clean-up-gate.workflow.md"
required_cleanup_routes=(
  WORKFLOW-COMMON_SDD_REFACTOR_PRODUCTION_CODE_WORKFLOW
  WORKFLOW-COMMON_SDD_REFACTOR_UNIT_TESTS_WORKFLOW
  WORKFLOW-COMMON_SDD_REFACTOR_INTEGRATION_TESTS_WORKFLOW
  WORKFLOW-COMMON_SDD_REFACTOR_HTTP_TESTS_WORKFLOW
)
for required_cleanup_route in "${required_cleanup_routes[@]}"; do
  rg -q "$required_cleanup_route" "$cleanup_gate" || fail "clean-up gate does not route $required_cleanup_route"
done

lifecycle_workflow="$repo_root/common/workflows/common-sdd-change-lifecycle.workflow.md"
required_lifecycle_routes=(
  WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW
  WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW
  WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW
  WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_MUTATION_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW
  WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW
  WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW
  WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW
  WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW
  WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW
  WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW
)
for required_lifecycle_route in "${required_lifecycle_routes[@]}"; do
  rg -Fq "$required_lifecycle_route" "$lifecycle_workflow" \
    || fail "SDD change lifecycle does not route $required_lifecycle_route"
done

spec_workflow="$repo_root/common/workflows/common-sdd-spec.workflow.md"
required_spec_routes=(
  WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW
  WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW
  WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW
  WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW
  WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW
  WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW
)
for required_spec_route in "${required_spec_routes[@]}"; do
  rg -Fq "$required_spec_route" "$spec_workflow" \
    || fail "SDD spec workflow does not route $required_spec_route"
done

role_contract="$repo_root/common/rules/common-agent-roles-and-handoffs.md"
required_role_routes=(
  WORKFLOW-COMMON_SDD_SPEC_WORKFLOW
  WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW
  WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW
  WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW
  WORKFLOW-COMMON_SDD_UPDATE_DOCUMENTATION_WORKFLOW
  WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_SECURITY_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_COVERAGE_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_MUTATION_GATE_WORKFLOW
  WORKFLOW-COMMON_SDD_CRITICAL_E2E_WORKFLOW
  WORKFLOW-COMMON_SDD_VALIDATE_CHANGE_WORKFLOW
  WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW
  WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW
  WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW
  WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW
  WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW
)
for required_role_route in "${required_role_routes[@]}"; do
  rg -Fq "$required_role_route" "$role_contract" \
    || fail "agent role contract does not route $required_role_route"
done

cqrs_granularity_surfaces=(
  common/rules/common-architecture-guardrails.md
  languages/go/rules/go-clean-architecture.md
  languages/csharp/rules/csharp-clean-architecture.md
  common/workflows/common-sdd-clean-up-gate.workflow.md
  languages/go/workflows/go-sdd-implement-change.workflow.md
  languages/csharp/workflows/csharp-sdd-implement-change.workflow.md
  common/skills/common-senior-engineering-style-skill.md
  languages/go/skills/go-ddd-cqrs-modeling-skill.md
  languages/csharp/skills/csharp-ddd-cqrs-modeling-skill.md
)
for cqrs_surface in "${cqrs_granularity_surfaces[@]}"; do
  rg -qi 'command.*query.*one|one.*command.*query' "$repo_root/$cqrs_surface" \
    || fail "$cqrs_surface does not require one command/query behavior per port"
  rg -qi 'one .*adapter.*(behavior|port)|one .*Infrastructure adapter' "$repo_root/$cqrs_surface" \
    || fail "$cqrs_surface does not mirror port granularity in Infrastructure"
  rg -qi 'repository-shaped|generic.*repositor|god repository' "$repo_root/$cqrs_surface" \
    || fail "$cqrs_surface does not reject repository-shaped grouping"
done

react_architecture_rule="$repo_root/languages/react/rules/react-feature-architecture.md"
rg -Fq 'Never add or preserve `eslint-disable`' "$react_architecture_rule" \
  || fail "React architecture rule does not prohibit inline ESLint suppression"
rg -Fq '// eslint-disable-next-line no-console' "$react_architecture_rule" \
  || fail "React architecture rule does not define the no-console alternative"

test_first_rule="$repo_root/common/rules/common-test-first-development.md"
required_test_first_contract=(
  '## Non-Negotiable Production Lock'
  '## Select The Test Before Writing It'
  '## RED → GREEN → BLUE (Refactor) Micro-Cycle'
  'BLUE is mandatory whenever GREEN adds or changes maintained production or test code'
  'Exactly 150 lines fails'
  'manual_qa: supplemental | not_applicable'
)
for required_test_first_clause in "${required_test_first_contract[@]}"; do
  rg -Fq "$required_test_first_clause" "$test_first_rule" \
    || fail "test-first rule is missing contract clause: $required_test_first_clause"
done

blue_contract_surfaces=(
  common/rules/common-test-first-development.md
  common/workflows/common-sdd-change-lifecycle.workflow.md
  languages/go/workflows/go-sdd-implement-change.workflow.md
  languages/csharp/workflows/csharp-sdd-implement-change.workflow.md
  languages/react/workflows/react-implement-feature.workflow.md
  languages/web/workflows/web-implement-frontend-change.workflow.md
  tools/windsurf/global-rules.md
)
for blue_surface in "${blue_contract_surfaces[@]}"; do
  rg -qi 'BLUE.*mandatory|mandatory.*BLUE' "$repo_root/$blue_surface" \
    || fail "$blue_surface does not require the BLUE TDD phase"
  rg -q '< 150' "$repo_root/$blue_surface" \
    || fail "$blue_surface does not enforce the canonical < 150 physical-line limit during BLUE"
  rg -qi 'production.*test|test.*production' "$repo_root/$blue_surface" \
    || fail "$blue_surface does not apply BLUE to production and test code"
  rg -qi 'value object' "$repo_root/$blue_surface" \
    || fail "$blue_surface does not record the BLUE Value Object decision"
  rg -qi 'Clean Architecture' "$repo_root/$blue_surface" \
    || fail "$blue_surface does not preserve architecture during BLUE"
done

blue_template="$repo_root/common/templates/red-green-blue-report.md"
for blue_template_clause in '## RED' '## GREEN' '## BLUE (Refactor)' 'Production refactor:' 'Test refactor:' 'Value-object decision and reason:' 'physical-line inventory (`< 150` each):' 'Post-BLUE focused and affected-scope results:'; do
  rg -Fq "$blue_template_clause" "$blue_template" \
    || fail "RED/GREEN/BLUE template is missing: $blue_template_clause"
done

test_first_workflows=(
  common/workflows/common-sdd-change-lifecycle.workflow.md
  common/workflows/common-sdd-fix-bug.workflow.md
  common/workflows/common-sdd-refactor-lifecycle.workflow.md
  common/workflows/common-sdd-review-test-evidence.workflow.md
  common/workflows/common-sdd-create-github-actions-pipeline.workflow.md
  common/workflows/common-rest-api-design.workflow.md
  common/workflows/common-aws-lambda-rest.workflow.md
  common/workflows/common-aws-sns-publish.workflow.md
  common/workflows/common-aws-sqs-consumer.workflow.md
  languages/go/workflows/go-sdd-implement-change.workflow.md
  languages/go/workflows/go-rest-api.workflow.md
  languages/go/workflows/go-sdd-refactor-code.workflow.md
  languages/csharp/workflows/csharp-sdd-implement-change.workflow.md
  languages/csharp/workflows/csharp-rest-api.workflow.md
  languages/csharp/workflows/csharp-sdd-refactor-code.workflow.md
  languages/react/workflows/react-implement-feature.workflow.md
  languages/react/workflows/react-rest-api-client.workflow.md
  languages/react/workflows/react-create-hbk-webapp-template.workflow.md
  languages/web/workflows/web-implement-frontend-change.workflow.md
)
for test_first_workflow in "${test_first_workflows[@]}"; do
  rg -Fq 'RULE-COMMON_TEST_FIRST_DEVELOPMENT' "$repo_root/$test_first_workflow" \
    || fail "$test_first_workflow does not apply RULE-COMMON_TEST_FIRST_DEVELOPMENT"
done

rg -Fq 'Manual QA, a build, typecheck, lint, coverage, or a test written after implementation cannot authorize production code.' "$test_first_rule" \
  || fail "test-first rule does not reject non-RED production authorization"
rg -Fq 'Manual or visual QA is supplemental only and never unlocks production code.' \
  "$repo_root/languages/react/workflows/react-implement-feature.workflow.md" \
  || fail "React implementation workflow allows manual QA to replace executable RED"

context_gate_id='WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW'
context_gate="$repo_root/common/workflows/common-sdd-context-snapshot-gate.workflow.md"
context_template="$repo_root/common/templates/ai-context-snapshot.md"
required_context_gate_workflows=(
  common/workflows/common-sdd-consolidate-archive.workflow.md
)
for context_gate_workflow in "${required_context_gate_workflows[@]}"; do
  rg -Fq "$context_gate_id" "$repo_root/$context_gate_workflow" \
    || fail "$context_gate_workflow does not route the final context-snapshot gate"
done
rg -Fq 'CONTEXT-SNAPSHOT-GATE: passed' "$context_gate" \
  || fail "context-snapshot gate does not define its canonical pass evidence"
rg -Fq -- '--snapshot specs/context/ai-snapshots/<snapshot>.md' "$context_gate" \
  || fail "context-snapshot gate does not target the final snapshot in executable validation"
for context_key in snapshot_id snapshot_title artifact_id artifact_title capability_id capability_title status spec_path archived_change_path captured_at source_revision supersedes superseded_by; do
  rg -q "^${context_key}:" "$context_template" \
    || fail "AI context snapshot template is missing $context_key"
done

spec_structure="$repo_root/common/rules/common-sdd-spec-structure.md"
spec_workflow="$repo_root/common/workflows/common-sdd-spec.workflow.md"
consolidate_workflow="$repo_root/common/workflows/common-sdd-consolidate-archive.workflow.md"
change_validator="$repo_root/tools/validate-sdd-change.sh"
for required_model_text in \
  'specs/capabilities/' \
  'specs/changes/active/' \
  'specs/changes/archive/' \
  '### L1 — Compact Change' \
  '### L2 — Standard Change' \
  '### L3 — Governed Change' \
  'There is no `new-linked-spec` action' \
  'Lifecycle state belongs in frontmatter and indexes, never in a directory suffix'; do
  rg -Fq "$required_model_text" "$spec_structure" \
    || fail "spec structure is missing canonical/delta contract: $required_model_text"
done
rg -Fq 'WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW' "$consolidate_workflow" \
  || fail "consolidation workflow has no canonical workflow ID"
rg -Fq 'modify + create_delta' "$spec_workflow" \
  || fail "spec workflow does not evolve an existing canonical owner through a delta"
rg -Fq 'L1 production change has no compact specs/changes/active/<change>/change.md' "$change_validator" \
  || fail "SDD validator does not enforce the compact L1 profile"
rg -Fq 'L3 change has no exhaustive traceability.yaml' "$change_validator" \
  || fail "SDD validator does not reserve exhaustive traceability for L3"

for application_first_surface in \
  common/rules/common-inside-out-development.md \
  common/rules/common-sdd-agentic-discipline.md \
  common/workflows/common-sdd-change-lifecycle.workflow.md \
  languages/go/workflows/go-sdd-implement-change.workflow.md \
  languages/csharp/workflows/csharp-sdd-implement-change.workflow.md \
  tools/windsurf/global-rules.md; do
  rg -q 'Application RED first' "$repo_root/$application_first_surface" \
    || fail "$application_first_surface does not require Application RED first"
done
if rg -n 'Domain RED first|Application RED after the domain gate|order backend work Domain -> Application|Domain RED/GREEN/BLUE.*(then Application RED|→ Application RED)|Open layers in order: domain, application' \
  "$repo_root/common" "$repo_root/languages" "$repo_root/tools/windsurf/global-rules.md"; then
  fail "catalog contains obsolete Domain-first implementation order"
fi

go_assertion_surfaces=(
  languages/go/rules/go-business-logic-unit-tests.md
  languages/go/rules/go-clean-code.md
  languages/go/rules/go-use-cases.md
  languages/go/rules/go-test-suites.md
  languages/go/rules/go-http-integration-tests.md
  languages/go/skills/go-backend-senior-skill.md
  languages/go/skills/go-business-logic-testing-skill.md
  languages/go/workflows/go-sdd-implement-change.workflow.md
  common/rules/common-test-assertion-structure.md
  common/workflows/common-sdd-refactor-unit-tests.workflow.md
  common/workflows/common-sdd-migrate-legacy-tests.workflow.md
  tools/windsurf/global-rules.md
)
for go_assertion_surface in "${go_assertion_surfaces[@]}"; do
  rg -Fq 'RULE-GO_TEST_ASSERTIONS' "$repo_root/$go_assertion_surface" \
    || fail "$go_assertion_surface does not apply the canonical Go assertion policy"
done
if rg -n 'Do not use `require\.NoError|MUST NOT use `require\.NoError|never `require\.NoError|idiomatic assertion form' \
  "$repo_root/common" "$repo_root/languages/go"; then
  fail "catalog contains obsolete Go error-assertion policy"
fi
if rg -n '^[[:space:]]+t\.(Errorf?|Fatalf?)\(' "$repo_root/languages/go"; then
  fail "Go test examples contain manual failure assertions instead of Testify"
fi

if [[ "$catalog_failed" -ne 0 ]]; then
  exit 1
fi

printf 'PASS: agent catalog metadata, IDs, links, loading budget, and shared thresholds\n'
