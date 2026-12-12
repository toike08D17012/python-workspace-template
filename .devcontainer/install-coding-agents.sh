#!/usr/bin/env bash

REPO_ROOT="$(git rev-parse --show-toplevel)"

# Install coding agents
"${REPO_ROOT}/scripts/coding-agents/installer/install-antigravity-cli.sh"
"${REPO_ROOT}/scripts/coding-agents/installer/install-claude-code.sh"
"${REPO_ROOT}/scripts/coding-agents/installer/install-codex.sh"

sudo apt-get update

sudo DEBIAN_FRONTEND=noninteractive \
    apt-get install -y --no-install-recommends \
    ripgrep \
    fd-find \
    jq \
    gh \
    tree

sudo ln -sf /usr/bin/fdfind /usr/local/bin/fd
