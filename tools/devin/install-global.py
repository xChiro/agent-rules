#!/usr/bin/env python3
"""Link generated Devin skills and shared agent profiles into user config."""
import argparse
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify installation without changing it")
    default = Path(os.environ.get("XDG_CONFIG_HOME", str(Path.home() / ".config"))) / "devin/skills"
    parser.add_argument("--skills-dir", type=Path, default=default)
    parser.add_argument("--agents-dir", type=Path)
    args = parser.parse_args()
    subprocess.run([sys.executable, str(ROOT / "tools/devin/generate-skills.py"), "--check"], check=True)
    skills = sorted(path.parent for path in (ROOT / "devin/skills").glob("*/SKILL.md"))
    destination = args.skills_dir.expanduser().absolute()
    agents = sorted((ROOT / "devin/agents").glob("*.md"))
    agents_destination = (args.agents_dir or destination.parent / "agents").expanduser().absolute()
    # Preflight every name before mutating anything; unrelated customizations are preserved.
    for skill in skills:
        installed = destination / skill.name
        if installed.is_symlink() and installed.resolve() == skill.resolve():
            continue
        if installed.exists() or installed.is_symlink():
            raise ValueError(f"Existing skill conflicts with installation: {installed}")
        if args.check:
            raise ValueError(f"Missing installed skill: {installed}")
    for agent in agents:
        installed = agents_destination / agent.name
        if installed.is_symlink() and installed.resolve() == agent.resolve():
            continue
        if installed.exists() or installed.is_symlink():
            raise ValueError(f"Existing agent conflicts with installation: {installed}")
        if args.check:
            raise ValueError(f"Missing installed agent: {installed}")
    if not args.check:
        destination.mkdir(parents=True, exist_ok=True)
        agents_destination.mkdir(parents=True, exist_ok=True)
        for skill in skills:
            installed = destination / skill.name
            if not installed.is_symlink():
                installed.symlink_to(skill, target_is_directory=True)
        for agent in agents:
            installed = agents_destination / agent.name
            if not installed.is_symlink():
                installed.symlink_to(agent)
    for skill in skills:
        installed = destination / skill.name / "SKILL.md"
        if installed.read_bytes() != (skill / "SKILL.md").read_bytes():
            raise ValueError(f"Installed skill differs: {installed}")
    for agent in agents:
        installed = agents_destination / agent.name
        if installed.read_bytes() != agent.read_bytes():
            raise ValueError(f"Installed agent differs: {installed}")
    print(f"{'Verified' if args.check else 'Installed'} {len(skills)} Devin skills and {len(agents)} agents")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error)) from error
