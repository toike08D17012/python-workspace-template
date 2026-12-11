#!/usr/bin/env bash

set -euo pipefail

main() {
    local hook_dir

    hook_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
    # Change to the root of the repository
    cd "${hook_dir}/../.."

    exec pre-commit run --all-files
}

main "$@"
