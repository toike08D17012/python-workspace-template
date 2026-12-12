#!/usr/bin/env bash

set -euo pipefail

# Install coding agents
./scripts/coding-agents/installer/install-antigravity-cli.sh
./scripts/coding-agents/installer/install-claude-code.sh
./scripts/coding-agents/installer/install-codex.sh
