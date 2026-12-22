#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

CODEIUM_HOME="$scratch/codeium" \
WINDSURF_HOME="$scratch/codeium/windsurf" \
SYSTEM_WINDSURF_HOME="$scratch/system" \
SKIP_MCP_CONFIG=1 \
  bash "$repo_root/tools/windsurf/install-global.sh" >"$scratch/install.log" 2>&1

canonical="$scratch/codeium/windsurf/common"
if ! cmp -s "$repo_root/common/phase-loading.md" "$canonical/phase-loading.md"; then
  echo 'FAIL: installed catalog is missing the current phase loading guide' >&2
  exit 1
fi

for source in \
  "$canonical/skills/common-senior-engineering-style-skill.md" \
  "$canonical/languages/go/skills/go-backend-senior-skill.md" \
  "$canonical/languages/go/workflows/go-sdd-implement-change.workflow.md"; do
  python3 - "$source" <<'PY'
import re
import sys
from pathlib import Path

source = Path(sys.argv[1])
for link in re.findall(r'\]\((\.{1,2}/[^)#]+)(?:#[^)]*)?\)', source.read_text()):
    if not (source.parent / link).is_file():
        raise SystemExit(f'FAIL: installed {source.name} has broken link {link}')
PY
done

shasum -a 256 -c "$canonical/manifest.sha256" >/dev/null
echo 'PASS: installed phase loading guide, canonical links, and manifest'
