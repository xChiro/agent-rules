#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/../.." && pwd)"

bash "$repo_root/tools/validate-agent-catalog.sh"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
legacy_fixture_root="$tmp_dir/legacy-catalog"
mkdir -p "$legacy_fixture_root"
cp -R "$repo_root/." "$legacy_fixture_root"

printf '\nThe parent owns Gates 1–4.\n' >> "$legacy_fixture_root/languages/web/workflows/web-implement-frontend-change.workflow.md"
if AGENT_CATALOG_ROOT="$legacy_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/stdout" 2>"$tmp_dir/stderr"; then
  echo "FAIL: legacy Gates 1-4 wording was accepted" >&2
  exit 1
fi
rg -q 'legacy completion lifecycle' "$tmp_dir/stderr"

cleanup_fixture_root="$tmp_dir/cleanup-catalog"
mkdir -p "$cleanup_fixture_root"
cp -R "$repo_root/." "$cleanup_fixture_root"
missing_route='WORKFLOW-COMMON_SDD_REFACTOR_UNIT_TESTS_WORKFLOW'
sed -i.bak "/$missing_route/d" "$cleanup_fixture_root/common/workflows/common-sdd-clean-up-gate.workflow.md"
if AGENT_CATALOG_ROOT="$cleanup_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/cleanup-stdout" 2>"$tmp_dir/cleanup-stderr"; then
  echo "FAIL: clean-up gate without unit-test routing was accepted" >&2
  exit 1
fi
rg -q "clean-up gate does not route $missing_route" "$tmp_dir/cleanup-stderr"

lifecycle_fixture_root="$tmp_dir/lifecycle-catalog"
mkdir -p "$lifecycle_fixture_root"
cp -R "$repo_root/." "$lifecycle_fixture_root"
missing_lifecycle_route='WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW'
sed -i.bak "/$missing_lifecycle_route/d" "$lifecycle_fixture_root/common/workflows/common-sdd-change-lifecycle.workflow.md"
if AGENT_CATALOG_ROOT="$lifecycle_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/lifecycle-stdout" 2>"$tmp_dir/lifecycle-stderr"; then
  echo "FAIL: SDD lifecycle without specialized Gate 3 routing was accepted" >&2
  exit 1
fi
rg -q "SDD change lifecycle does not route $missing_lifecycle_route" "$tmp_dir/lifecycle-stderr"

roles_fixture_root="$tmp_dir/roles-catalog"
mkdir -p "$roles_fixture_root"
cp -R "$repo_root/." "$roles_fixture_root"
missing_role_route='WORKFLOW-COMMON_SDD_VALIDATE_CHANGE_WORKFLOW'
sed -i.bak "/$missing_role_route/d" "$roles_fixture_root/common/rules/common-agent-roles-and-handoffs.md"
if AGENT_CATALOG_ROOT="$roles_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/roles-stdout" 2>"$tmp_dir/roles-stderr"; then
  echo "FAIL: agent roles without final validation routing were accepted" >&2
  exit 1
fi
rg -q "agent role contract does not route $missing_role_route" "$tmp_dir/roles-stderr"

cqrs_fixture_root="$tmp_dir/cqrs-catalog"
mkdir -p "$cqrs_fixture_root"
cp -R "$repo_root/." "$cqrs_fixture_root"
sed -i.bak '/Map each port to one Infrastructure adapter/d' "$cqrs_fixture_root/languages/go/workflows/go-sdd-implement-change.workflow.md"
if AGENT_CATALOG_ROOT="$cqrs_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/cqrs-stdout" 2>"$tmp_dir/cqrs-stderr"; then
  echo "FAIL: Go workflow without one Infrastructure adapter per CQRS port was accepted" >&2
  exit 1
fi
rg -q 'does not mirror port granularity in Infrastructure' "$tmp_dir/cqrs-stderr"

react_fixture_root="$tmp_dir/react-catalog"
mkdir -p "$react_fixture_root"
cp -R "$repo_root/." "$react_fixture_root"
sed -i.bak '/Never add or preserve `eslint-disable`/d' "$react_fixture_root/languages/react/rules/react-feature-architecture.md"
if AGENT_CATALOG_ROOT="$react_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/react-stdout" 2>"$tmp_dir/react-stderr"; then
  echo "FAIL: React rules without the ESLint suppression policy were accepted" >&2
  exit 1
fi
rg -q 'React architecture rule does not prohibit inline ESLint suppression' "$tmp_dir/react-stderr"

test_first_fixture_root="$tmp_dir/test-first-catalog"
mkdir -p "$test_first_fixture_root"
cp -R "$repo_root/." "$test_first_fixture_root"
sed -i.bak '/RULE-COMMON_TEST_FIRST_DEVELOPMENT/d' "$test_first_fixture_root/languages/web/workflows/web-implement-frontend-change.workflow.md"
if AGENT_CATALOG_ROOT="$test_first_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/test-first-stdout" 2>"$tmp_dir/test-first-stderr"; then
  echo "FAIL: production workflow without the test-first rule was accepted" >&2
  exit 1
fi
rg -q 'does not apply RULE-COMMON_TEST_FIRST_DEVELOPMENT' "$tmp_dir/test-first-stderr"

blue_fixture_root="$tmp_dir/blue-catalog"
mkdir -p "$blue_fixture_root"
cp -R "$repo_root/." "$blue_fixture_root"
sed -i.bak '/Complete mandatory BLUE for every opened layer with tests green/d' "$blue_fixture_root/languages/go/workflows/go-sdd-implement-change.workflow.md"
if AGENT_CATALOG_ROOT="$blue_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/blue-stdout" 2>"$tmp_dir/blue-stderr"; then
  echo "FAIL: Go workflow without mandatory BLUE was accepted" >&2
  exit 1
fi
rg -q 'does not require the BLUE TDD phase' "$tmp_dir/blue-stderr"

manual_qa_fixture_root="$tmp_dir/manual-qa-catalog"
mkdir -p "$manual_qa_fixture_root"
cp -R "$repo_root/." "$manual_qa_fixture_root"
sed -i.bak 's/Manual or visual QA is supplemental only and never unlocks production code./Manual QA may replace automation./' "$manual_qa_fixture_root/languages/react/workflows/react-implement-feature.workflow.md"
if AGENT_CATALOG_ROOT="$manual_qa_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/manual-qa-stdout" 2>"$tmp_dir/manual-qa-stderr"; then
  echo "FAIL: React workflow without executable RED discipline was accepted" >&2
  exit 1
fi
rg -q 'React implementation workflow allows manual QA to replace executable RED' "$tmp_dir/manual-qa-stderr"

context_gate_fixture_root="$tmp_dir/context-gate-catalog"
mkdir -p "$context_gate_fixture_root"
cp -R "$repo_root/." "$context_gate_fixture_root"
sed -i.bak '/WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW/d' "$context_gate_fixture_root/common/workflows/common-sdd-consolidate-archive.workflow.md"
if AGENT_CATALOG_ROOT="$context_gate_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/context-gate-stdout" 2>"$tmp_dir/context-gate-stderr"; then
  echo "FAIL: consolidation without conditional context routing was accepted" >&2
  exit 1
fi
rg -q 'does not route the final context-snapshot gate' "$tmp_dir/context-gate-stderr"

application_first_fixture_root="$tmp_dir/application-first-catalog"
mkdir -p "$application_first_fixture_root"
cp -R "$repo_root/." "$application_first_fixture_root"
printf '\n- Application RED after the domain gate.\n' >> "$application_first_fixture_root/common/rules/common-agent-roles-and-handoffs.md"
if AGENT_CATALOG_ROOT="$application_first_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/application-first-stdout" 2>"$tmp_dir/application-first-stderr"; then
  echo "FAIL: obsolete Domain-first implementation order was accepted" >&2
  exit 1
fi
rg -q 'catalog contains obsolete Domain-first implementation order' "$tmp_dir/application-first-stderr"

go_assertions_fixture_root="$tmp_dir/go-assertions-catalog"
mkdir -p "$go_assertions_fixture_root"
cp -R "$repo_root/." "$go_assertions_fixture_root"
printf '\n- Do not use `require.NoError(t, err)`; prefer manual error checks.\n' >> "$go_assertions_fixture_root/languages/go/rules/go-clean-code.md"
if AGENT_CATALOG_ROOT="$go_assertions_fixture_root" bash "$repo_root/tools/validate-agent-catalog.sh" >"$tmp_dir/go-assertions-stdout" 2>"$tmp_dir/go-assertions-stderr"; then
  echo "FAIL: obsolete Go error-assertion policy was accepted" >&2
  exit 1
fi
rg -q 'catalog contains obsolete Go error-assertion policy' "$tmp_dir/go-assertions-stderr"

echo "PASS: catalog validator rejects legacy lifecycle, routing, quality, TDD/BLUE, context, Application-first, and Go assertion regressions"
