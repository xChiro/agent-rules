#!/usr/bin/env python3
"""Generate Devin entrypoints from the canonical catalog without copying procedures."""
import argparse
import json
import re
from pathlib import Path

MARKER = "<!-- generated-by: agent-rules/tools/devin/generate-skills.py -->"
ROOT = Path(__file__).resolve().parents[2]


def metadata(path):
    text = path.read_text()
    if not text.startswith("---\n"):
        raise ValueError(f"Missing frontmatter: {path}")
    header = text.split("---\n", 2)[1]
    values = dict(re.findall(r"^(\w+): (.+)$", header, re.MULTILINE))
    # The canonical catalog requires double-quoted descriptions.
    values["description"] = json.loads(values["description"])
    return values


def render(root):
    output, rows, names, ids = {}, [], set(), set()
    sources = sorted((root / "common").rglob("*.md"))
    sources += sorted((root / "languages").rglob("*.md"))
    for source in sources:
        kind = source.parent.name
        if kind not in {"rules", "workflows", "skills"}:
            continue
        meta = metadata(source)
        identity = meta[{"rules": "rule_id", "workflows": "workflow_id", "skills": "skill_id"}[kind]]
        if identity in ids:
            raise ValueError(f"Duplicate canonical ID: {identity}")
        ids.add(identity)
        relative = source.relative_to(root).as_posix()
        name = "-"
        if kind != "rules":
            name = source.name.removesuffix(".workflow.md") if kind == "workflows" else meta["name"]
            if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", name) or len(name) >= 64 or name in names:
                raise ValueError(f"Invalid or duplicate skill name: {name}")
            names.add(name)
            title = re.search(r"^# (.+)$", source.read_text(), re.MULTILINE).group(1)
            output[f"skills/{name}/SKILL.md"] = (
                f"---\nname: {name}\ndescription: {json.dumps(meta['description'])}\n---\n\n"
                f"{MARKER}\n\n# {title}\n\n"
                f"Canonical identity: `{identity}`.\n\n"
                "Read [Devin routing](../../routing.md), then read and follow the complete "
                f"[canonical procedure](../../../{relative}) before acting.\n\n"
                "Resolve relative links from this skill's real directory in the agent-rules "
                "checkout (resolve installation symlinks first), never from the consumer project's cwd. "
                "Preserve the canonical gates, evidence, IDs, and scope. "
                "Resolve supporting workflow IDs through the catalog as Devin skills; "
                "execute them inline when skill invocation is unavailable.\n"
            )
        rows.append(f"{identity}\t{name}\t{relative}\n")
    output["catalog.tsv"] = "canonical_id\tdevin_skill\tsource\n" + "".join(rows)
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Fail on missing or stale generated files")
    parser.add_argument("--root", type=Path, default=ROOT, help="Catalog checkout")
    args = parser.parse_args()
    root = args.root.resolve()
    expected = render(root)
    destination = root / "devin"
    existing = {p.relative_to(destination).as_posix() for p in (destination / "skills").glob("*/SKILL.md")}
    obsolete = existing - expected.keys()
    for relative in existing:
        if MARKER not in (destination / relative).read_text():
            raise ValueError(f"Refusing to replace an unmanaged skill: {relative}")
    changed = [p for p, text in expected.items()
               if not (destination / p).is_file() or (destination / p).read_text() != text]
    if args.check:
        if changed or obsolete:
            raise ValueError(f"Devin catalog is stale: {sorted(set(changed) | obsolete)}; run {parser.prog}")
    else:
        for relative in sorted(obsolete):
            path = destination / relative
            path.unlink()
            if not any(path.parent.iterdir()):
                path.parent.rmdir()
        for relative in changed:
            path = destination / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(expected[relative])
    print(f"{'Verified' if args.check else 'Generated'} {len(expected) - 1} Devin skills and canonical ID routing")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError) as error:
        raise SystemExit(str(error)) from error
