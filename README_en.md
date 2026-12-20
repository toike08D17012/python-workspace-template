---
title: Python Workspace Template
description: Python development template with Dev Container, uv, Ruff, and Mypy
---

# Python Workspace Template

[日本語](README.md) | English

A template repository for Python projects. It provides a development environment based on Dev Container and `uv`, wrappers for Ruff, Mypy, and pytest, and shared Coding Agent assets for Codex and Claude Code.

## 1. Initial customization

When creating a project from this template, update these items first:

- The project description in `README.md` and `README_en.md`
- The directory name `src/python_workspace_template/` (for example, `src/<repository_name>/`)
- `image`, `volumes`, and `working_dir` in `docker/docker-compose.yml`
- `name` and `workspaceFolder` in `.devcontainer/devcontainer.json`
  - `workspaceFolder` is a hard-coded absolute path (no environment variables). Right after cloning, change `/home/kujira/workspace/python-workspace-template` to `/home/kujira/workspace/<repository_name>`, where `<repository_name>` is the cloned directory name.

## 2. Features

- **Dependency management:** `uv`
- **Development environment:** VS Code Dev Container
- **Lint / formatting:** Ruff
- **Type checking:** Mypy
- **Testing:** pytest
- **Machine learning:** Dynamic PyTorch installation configuration for CPU / CUDA
- **Coding agents:** Shared instructions, skills, and subagent definitions maintained in the repository

## 3. Getting started

### 3.1 Coding agent configuration

This repository keeps shared instructions in [AGENTS.md](AGENTS.md) and skills in [`.agents/skills/`](.agents/skills/). Claude Code imports the shared instructions through [`.claude/CLAUDE.md`](.claude/CLAUDE.md) and accesses the same skills through the `.claude/skills` symlink. The checkout already contains these files.

### 3.2 Start the Dev Container

Open the repository in VS Code and start the container using the Dev Containers extension. `postCreateCommand` runs `uv sync` to set up the development environment.

### 3.3 Add dependencies

```bash
uv add <package_name>
```

## 4. Quality checks

Use the wrappers in `scripts/pre-commit/` for project validation. **Use read-only options when checking status, and apply automatic fixes only when changes are intended.** For a localized change, begin with the affected files or relevant tests; expand the scope only when needed.

### 4.1 Verification only (no automatic source edits)

```bash
./scripts/pre-commit/ruff-check.sh .
./scripts/pre-commit/ruff-format.sh --check .
./scripts/pre-commit/mypy.sh .
./scripts/pre-commit/pytest.sh
```

These are examples of project-wide checks. For routine small changes, pass a specific file, directory, or test node to the relevant wrapper. Once the necessary checks succeed, there is no need to repeat them unless related files or configuration change.

`pytest.sh` treats pytest exit code `5` (no tests collected) as a successful wrapper exit. This does **not** mean the tests passed: no tests were executed.

### 4.2 Explicit automatic fixes and formatting

```bash
# Apply lint fixes to a focused target
./scripts/pre-commit/ruff-check.sh --fix src/package/module.py

# Format a focused target
./scripts/pre-commit/ruff-format.sh src/package/module.py
```

Do not add `--fix` or run a writing formatter for a verification-only request. Use Ruff's `--unsafe-fixes` only with explicit authorization.

The scripts run tools directly from PATH in the current environment. To run them on the host, install the project development dependencies, `shfmt`, and `shellcheck` in that environment.

## 5. Open a Docker shell

`docker/docker-compose.yml` is a single Compose file with GPU configuration under the `gpu` profile. `docker/run-docker.sh` checks `nvidia-smi` and selects the `app-gpu` service when an NVIDIA GPU is available, or `app` otherwise. Pass `--match-host-ids` to match the container account to the host UID and GID.

```bash
# Start the default shell
./docker/run-docker.sh
```

To work in the container, run the commands from the previous section in the shell you opened.

## 6. Switch the Docker base image

The default base image is `ubuntu:24.04`. For GPU / ML workloads, replace the first line of `docker/Dockerfile`:

```dockerfile
# Default
FROM ubuntu:24.04

# CUDA-capable example (use instead of the default)
FROM nvidia/cuda:13.0.2-cudnn-runtime-ubuntu24.04
```

## 7. Coding Agent workflow

Use the skill that matches the request.

| Skill | Responsibility |
| --- | --- |
| `repository-research` | Investigate a focused question with evidence or create and refresh a repository map |
| `implementation-plan` | Identify grounded change locations, implementation order, and validation |
| `implementation-review` | Review requirements coverage, regressions, and test adequacy |
| `verify-changes` | Run repository wrappers for the requested or affected scope |
| `agent-usage` | Show quota usage and reset times for Claude Code, Codex, and Antigravity |

For a typical implementation request, investigate, plan, implement, and verify in the same workflow. Ask for user input when an unresolved decision materially affects scope, compatibility, or another significant constraint.

When the request is limited to research, planning, or review, return the requested findings or plan. Share plans in the conversation by default and save them when requested or needed for handoff. Start with checks directly related to the change and expand coverage for changes that affect shared APIs, CI, or other broad surfaces.

Delegate non-trivial research, implementation, review, and verification to subagents by default. See [AGENTS.md](AGENTS.md#subagent-delegation) for delegation criteria and the main agent's responsibilities.

When a supported Codex version loads the [project configuration](.codex/config.toml), it limits concurrent open subagents to three and delegation depth to one level. [Codex configuration schema](https://github.com/openai/codex/blob/main/codex-rs/core/config.schema.json)

The Claude Code [project settings](.claude/settings.json) configure a concurrency limit of three for Agent tool launches (v2.1.217 or later). Exceptions include resumed agents and ultracode. The shared instructions govern nested delegation. [Claude Code subagent limits](https://code.claude.com/docs/en/sub-agents#concurrent-subagent-limit)

For important design decisions or high-risk changes, `external-reviewer` requests a review from the other coding agent (Codex from Claude Code, Claude Code from Codex). `scripts/coding-agents/cross-review.sh` launches the other CLI with review-only instructions and saves the result in a temporary directory. Both CLIs must be installed and logged in. `.codex/config.toml` grants the network access and `~/.claude` write access that Codex needs to launch Claude Code.

Run `scripts/coding-agents/usage.sh` to check quota usage and reset times for all three CLIs (pass `--pretty` for progress bars, colors, and reset countdowns).

## 8. Main directories

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | Shared coding agent guidelines |
| `.agents/instructions/` | Language-specific and task-specific instructions |
| `.agents/skills/` | Canonical Skills (`.claude/skills` is a symlink to this directory) |
| `.agents/agents/` | Canonical subagent definitions (`.claude/agents` is a symlink; `.codex/agents/*.toml` is generated by `scripts/coding-agents/generate_codex_agents.py` and checked by pre-commit) |
| `.devcontainer/` | VS Code Dev Container configuration |
| `docker/` | Dockerfile, Compose, and command wrapper |
| `scripts/coding-agents/` | CLI installation, usage checks, Codex subagent generation, and the cross-agent review wrapper and prompts |
| `scripts/pre-commit/` | Quality-check wrappers |
| `src/` | Python source code |
| `tests/` | Tests |
