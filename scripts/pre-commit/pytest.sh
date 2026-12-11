#!/usr/bin/env bash

set -euo pipefail

main() {
    local hook_dir
    local return_code=0

    hook_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

    # Move to the project root directory.
    cd "${hook_dir}/../.."

    pytest "$@" || return_code=$?

    if [[ "${return_code}" -eq 5 ]]; then
        echo "No tests collected. Treating pytest exit code 5 as success."
        exit 0
    fi

    exit "${return_code}"
}

main "$@"
