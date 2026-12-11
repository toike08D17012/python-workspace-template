"""Generate Codex subagent definitions from the shared agent definitions.

The shared definitions in `.agents/agents/*.md` use the Claude Code subagent format
(YAML frontmatter + Markdown body), and `.claude/agents` is a symlink to that directory.
This script renders them into `.codex/agents/*.toml`.

Usage:
    python scripts/coding-agents/generate_codex_agents.py          # write files
    python scripts/coding-agents/generate_codex_agents.py --check  # fail if outdated
"""

import argparse
import json
import sys
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[2]
SOURCE_DIR = REPO_ROOT / ".agents" / "agents"
CODEX_DIR = REPO_ROOT / ".codex" / "agents"


def parse_agent(path: Path) -> tuple[dict[str, str], str]:
    """Split a shared agent file into scalar frontmatter fields and the body.

    Only single-line `key: value` fields are returned; list fields such as `tools`
    are Claude-specific and ignored.
    """
    text = path.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        raise ValueError(f"{path}: missing frontmatter")
    end = text.find("\n---\n", 4)
    if end == -1:
        raise ValueError(f"{path}: unterminated frontmatter")

    fields: dict[str, str] = {}
    for line in text[4:end].splitlines():
        key, sep, value = line.partition(":")
        if sep and not line.startswith(" ") and value.strip():
            fields[key.strip()] = value.strip()
    for required in ("name", "description"):
        if required not in fields:
            raise ValueError(f"{path}: missing '{required}' in frontmatter")
    return fields, text[end + len("\n---\n") :]


def render_codex(fields: dict[str, str], body: str, path: Path) -> str:
    """Render a Codex agent TOML document."""
    if "'''" in body:
        raise ValueError(f"{path}: body must not contain ''' (TOML literal string delimiter)")
    # JSON string escaping is a valid subset of TOML basic string escaping.
    name = json.dumps(fields["name"], ensure_ascii=False)
    description = json.dumps(fields["description"], ensure_ascii=False)
    return f"name = {name}\ndescription = {description}\ndeveloper_instructions = '''\n{body}'''\n"


def build_outputs() -> dict[Path, str]:
    """Return the expected Codex files keyed by output path."""
    outputs: dict[Path, str] = {}
    for source in sorted(SOURCE_DIR.glob("*.md")):
        fields, body = parse_agent(source)
        outputs[CODEX_DIR / f"{fields['name']}.toml"] = render_codex(fields, body, source)
    return outputs


def main() -> int:
    """Generate or check Codex agent files."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="only report outdated files")
    args = parser.parse_args()

    expected = build_outputs()
    existing = set(CODEX_DIR.glob("*.toml"))
    stale = sorted(existing - expected.keys())
    outdated = sorted(p for p, c in expected.items() if not p.exists() or p.read_text(encoding="utf-8") != c)

    if args.check:
        for path in outdated + stale:
            print(f"Outdated: {path.relative_to(REPO_ROOT)}", file=sys.stderr)
        if outdated or stale:
            print("Run: python scripts/coding-agents/generate_codex_agents.py", file=sys.stderr)
            return 1
        return 0

    CODEX_DIR.mkdir(parents=True, exist_ok=True)
    for path in outdated:
        path.write_text(expected[path], encoding="utf-8")
    for path in stale:
        path.unlink()
    return 0


if __name__ == "__main__":
    sys.exit(main())
