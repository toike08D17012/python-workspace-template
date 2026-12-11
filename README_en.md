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
- **Coding Agents:** A CLI that distributes shared instructions, Skills, and Agents to host-specific locations

## 3. Getting started

### 3.1 Distribute Coding Agent assets

In a checkout of [Dev Agent Kit](https://github.com/toike08D17012/dev-agent-kit), run `uv sync` and specify the destination repository.

```bash
uv run dev-agent-kit --target-dir /path/to/repository
```

By default, the command generates files for GitHub Copilot, Codex, and Claude Code. It fails if an existing destination file has different contents. Use `--force` only when you intend to overwrite those generated files.

```bash
uv run dev-agent-kit --target-dir /path/to/repository --force
```

Use `--disable-copilot`, `--disable-codex`, or `--disable-claude-code` to disable an individual target. `AGENTS.md` and `.agents/instructions/*.md` are always generated. When any tool is enabled, the kit also generates `.agents/skills/` and `.agents/agents/`. The command does not generate `.github/copilot-instructions.md` or `.github/skills/`.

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

When the distributed Skills are installed, their responsibilities are separated to avoid duplicate research and excessive verification.

| Skill | Responsibility |
| --- | --- |
| `repository-overview` | Create a repository map and refresh it when relevant changes occur |
| `targeted-repository-research` | Investigate a specific feature or change impact within the necessary scope |
| `implementation-plan` | Document an implementation approach and a minimal validation plan |
| `run-ruff-check` / `run-ruff-format` | Verify lint/formatting or apply authorized automatic changes |
| `run-mypy` / `run-pytest` | Run type checks and tests through dedicated wrappers |

For code changes, reuse relevant research and use `design-alignment` when the conditions in `AGENTS.md` apply. Each Skill should stop after the required scope passes rather than repeating project-wide validation without a reason.

## 8. Main directories

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | Generated shared Coding Agent guidelines |
| `.agents/instructions/` | Generated language-specific and task-specific instructions |
| `.agents/skills/` | Canonical Skills (`.claude/skills` is a symlink to this directory) |
| `.agents/agents/` | Canonical subagent definitions (`.claude/agents` is a symlink; `.codex/agents/*.toml` is generated by `scripts/coding-agents/generate_codex_agents.py` and checked by pre-commit) |
| `.devcontainer/` | VS Code Dev Container configuration |
| `docker/` | Dockerfile, Compose, and command wrapper |
| `scripts/pre-commit/` | Quality-check wrappers |
| `src/` | Python source code |
| `tests/` | Tests |
