"""Tests for the external-reviewer substitution in the Codex agent generator."""

import importlib.util
from pathlib import Path

import pytest


SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "coding-agents" / "generate_codex_agents.py"
_spec = importlib.util.spec_from_file_location("generate_codex_agents", SCRIPT)
assert _spec is not None and _spec.loader is not None
gen = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(gen)

FIELDS = {"name": "external-reviewer", "description": "d"}


def test_external_reviewer_targets_claude() -> None:
    """The Codex external reviewer must invoke Claude Code."""
    out = gen.render_codex(FIELDS, "run --reviewer codex --type plan\n", Path("external-reviewer.md"))
    assert "--reviewer claude" in out
    assert "--reviewer codex" not in out


@pytest.mark.parametrize("body", ["no reviewer\n", "--reviewer codex\n--reviewer codex\n"])
def test_external_reviewer_requires_exactly_one_occurrence(body: str) -> None:
    """Zero or multiple occurrences fail generation."""
    with pytest.raises(ValueError, match="exactly one"):
        gen.render_codex(FIELDS, body, Path("external-reviewer.md"))


def test_other_agents_are_not_substituted() -> None:
    """Only external-reviewer.md is rewritten, regardless of its frontmatter name."""
    out = gen.render_codex(FIELDS, "--reviewer codex\n", Path("code-reviewer.md"))
    assert "--reviewer codex" in out


def test_shared_definition_renders() -> None:
    """The real shared definition passes the occurrence check."""
    outputs = gen.build_outputs()
    assert "--reviewer claude" in outputs[gen.CODEX_DIR / "external-reviewer.toml"]
