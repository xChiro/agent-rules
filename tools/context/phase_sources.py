"""Validate catalog identities and contain every source read inside its checkout."""
import csv
import hashlib
import re
from pathlib import Path


def contained(root, relative):
    path = Path(relative)
    if path.is_absolute() or ".." in path.parts:
        raise ValueError("Invalid catalog-relative path")
    resolved = (root / path).resolve(strict=True)
    if not resolved.is_relative_to(root) or not resolved.is_file():
        raise ValueError("Source must be a file inside the catalog")
    return resolved


def catalog(root):
    with contained(root, "devin/catalog.tsv").open(newline="") as stream:
        reader = csv.DictReader(stream, delimiter="\t")
        if reader.fieldnames != ["canonical_id", "devin_skill", "source"]:
            raise ValueError("Invalid catalog header")
        result = {}
        for row in reader:
            identity, relative = row["canonical_id"], row["source"]
            if (None in row or not identity or not relative or identity in result
                    or not re.fullmatch(r"(?:RULE|SKILL|WORKFLOW)-[A-Z0-9_]+", identity)):
                raise ValueError("Invalid or duplicate catalog identity")
            result[identity] = relative
    return result


def sources(root, identities):
    index, rendered = catalog(root), []
    for identity in dict.fromkeys(identities):
        if identity not in index:
            raise ValueError("Unknown canonical identity: " + identity)
        relative = index[identity]
        content = contained(root, relative).read_text(encoding="utf-8")
        if not content.startswith("---\n") or "\n---\n" not in content[4:]:
            raise ValueError("Missing source metadata: " + identity)
        header = content.split("---\n", 2)[1]
        values = re.findall(r"^(?:rule|workflow|skill)_id: (\S+)\s*$", header, re.M)
        if values != [identity]:
            raise ValueError("Source identity mismatch: " + identity)
        digest = hashlib.sha256(content.encode()).hexdigest()
        rendered.append(f"## Source: {identity}\n\nPath: {relative}\nSHA256: {digest}\n\n{content.rstrip()}\n")
    return "\n".join(rendered)
