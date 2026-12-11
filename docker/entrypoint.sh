#!/usr/bin/env bash
set -euo pipefail

if [[ -n "${NEW_UID:-}" || -n "${NEW_GID:-}" ]]; then
    /usr/local/sbin/update-user-ids "${NEW_UID:-}" "${NEW_GID:-}"
fi

WORKSPACE="${WORK_DIR:-${HOME}/workspace}"
if [[ -f "${WORKSPACE}/pyproject.toml" ]]; then
    echo "📦 Installing project dependencies using UV..."
    gosu kujira bash -lc "cd \"${WORKSPACE}\" && uv sync --frozen"
fi

exec gosu kujira "$@"
