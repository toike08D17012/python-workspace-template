#!/usr/bin/env bash

REPO_ROOT="$(git rev-parse --show-toplevel)"

# Install coding agents
"${REPO_ROOT}/scripts/coding-agents/installer/install-antigravity-cli.sh"
"${REPO_ROOT}/scripts/coding-agents/installer/install-claude-code.sh"
"${REPO_ROOT}/scripts/coding-agents/installer/install-codex.sh"

# Install tools for coding agents
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive \
    apt-get install -y --no-install-recommends \
    ripgrep \
    file \
    fd-find \
    jq \
    tree \
    sqlite3

sudo curl -fsSL -o /usr/local/bin/yq \
    "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_$(dpkg --print-architecture)"
sudo chmod +x /usr/local/bin/yq

sudo ln -sf /usr/bin/fdfind /usr/local/bin/fd
