#!/usr/bin/env python3
"""Render complete current-phase canonical sources; no agent, network or authority."""
import argparse
import hashlib
import json
import sys
from pathlib import Path

from phase_sources import contained, sources

ROOT = Path(__file__).resolve().parents[2]


def selected(profile, args):
    phase = args.phase
    if args.risk == "L0":
        return profile["l0"] + args.extra
    result = profile["base"] + profile["phases"][phase]
    language = profile["languages"].get(args.language, {})
    result += language.get(phase, [])
    for boundary in sorted(set(args.boundary)):
        result += profile["boundaries"][boundary].get(phase, [])
        result += language.get("boundaries", {}).get(boundary, {}).get(phase, [])
    if args.risk == "L3" and phase in {"verify", "review"}:
        result += profile["l3_verification"]
    return result + args.extra


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--phase", required=True,
                        choices=["plan", "implement", "verify", "review", "context", "consolidate"])
    parser.add_argument("--language", required=True, choices=["none", "go", "csharp", "react", "web"])
    parser.add_argument("--risk", required=True, choices=["L0", "L1", "L2", "L3"])
    parser.add_argument("--extra", action="append", default=[], metavar="CANONICAL_ID")
    parser.add_argument("--boundary", action="append", default=[],
                        choices=["http", "persistence", "security", "ci"])
    args = parser.parse_args()
    try:
        root = args.root.resolve(strict=True)
        profile = json.loads(contained(root, "tools/context/profiles.json").read_text())
        body = sources(root, selected(profile, args))
        digest = hashlib.sha256(body.encode()).hexdigest()
        header = (f"# Canonical phase pack: {args.phase} / {args.language} / {args.risk}\n\n"
                  "Context only, not authorization. Complete selected sources follow.\n"
                  "Read project AGENTS, live change/approvals and ownership separately.\n"
                  "Selection is not exhaustive: add applicable boundary/primary procedures\n"
                  "before dependent work. No gate is waived by absence from this pack.\n"
                  f"Content SHA256: {digest}\n\n")
        sys.stdout.write(header + body)
    except (OSError, ValueError, KeyError, TypeError):
        print("Phase pack rejected: invalid, missing or unsafe catalog source/profile; "
              "validate the catalog and requested IDs.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
