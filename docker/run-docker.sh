#!/usr/bin/env bash

set -euo pipefail

usage() {
    cat <<'EOF'
Usage:
  ./docker/run-docker.sh [--match-host-ids] [COMMAND ...]
  ./docker/run-docker.sh -h | --help

Description:
  Runs the project container with automatic CPU/GPU switching.
  If NVIDIA GPU is available, it runs app-gpu with --profile gpu.
  Otherwise, it runs app.
  --match-host-ids  Match the container user to the local UID and GID.

Examples:
  ./docker/run-docker.sh
  ./docker/run-docker.sh pytest -q
  ./docker/run-docker.sh --match-host-ids pytest -q
EOF
}

main() {
    cd "$(dirname "$0")" || exit 1

    if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
        usage
        exit 0
    fi

    local match_host_ids=false
    if [[ "${1:-}" == "--match-host-ids" ]]; then
        match_host_ids=true
        shift
    fi
    if [[ "${1:-}" == "--" ]]; then
        shift
    fi

    # shellcheck source=docker/common.sh
    source common.sh

    local service_name="app"
    local -a profile_args=()

    if command -v nvidia-smi &>/dev/null && nvidia-smi >/dev/null 2>&1; then
        echo "NVIDIA GPU detected. Running with GPU profile."
        profile_args+=(--profile gpu)
        service_name="app-gpu"
    else
        echo "No NVIDIA GPU detected. Running in CPU mode."
    fi

    GITHUB_REPOSITORY="$(get_github_repository)"
    export GITHUB_REPOSITORY

    REPO_NAME="$(get_repository_name)"
    export REPO_NAME

    REPO_ROOT_BASENAME="$(get_repo_root_basename)"
    export REPO_ROOT_BASENAME

    # if bash_history does not exist,
    # create an empty file to avoid creating it as directory
    if [[ ! -f .bash_history ]]; then
        touch .bash_history
    fi

    local -a command=("$@")
    if ((${#command[@]} == 0)); then
        command=(bash)
    fi

    local -a docker_compose_cmd=(docker compose)
    if ((${#profile_args[@]} > 0)); then
        docker_compose_cmd+=("${profile_args[@]}")
    fi

    if ! docker compose pull; then
        echo "Remote image pull failed; building locally." >&2
        ./build-docker.sh
    fi

    docker_compose_cmd+=(run --rm)
    if [[ "${match_host_ids}" == true ]]; then
        docker_compose_cmd+=(-e "NEW_UID=$(id -u)" -e "NEW_GID=$(id -g)")
    fi
    docker_compose_cmd+=("${service_name}" "${command[@]}")

    "${docker_compose_cmd[@]}"
}

main "$@"
