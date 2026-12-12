#!/usr/bin/env bash
# Run an independent review with another coding agent CLI.
#
# Usage:
#   scripts/coding-agents/cross-review.sh --reviewer <codex|claude> --type <plan|implementation> < request.md
#
# Prints only the result directory path to stdout. The directory contains:
#   prompt.md   full prompt sent to the reviewer
#   review.md   reviewer's final answer
#   cli.log     reviewer CLI stdout (Codex progress log)
#   stderr.log  reviewer CLI stderr
#   exit_code   wrapper exit status; written last, so its presence marks completion
#
# Exit codes: 0 success, 2 usage error, 3 recursive invocation refused,
# 4 empty review, 124 timeout, 127 CLI not installed, 130/143 cancelled,
# otherwise the reviewer CLI exit code. Codes 2, 3 and 127 occur before the
# result directory is created.

set -euo pipefail

readonly TIMEOUT="${CROSS_REVIEW_TIMEOUT:-30m}"

result_dir=""
reviewer_pid=""
watchdog_pid=""

usage() {
    echo "Usage: $0 --reviewer <codex|claude> --type <plan|implementation> < request.md" >&2
    exit 2
}

build_prompt() {
    local prompt_dir="$1" review_type="$2"

    cat "${prompt_dir}/common.md"
    printf '\n'
    cat "${prompt_dir}/${review_type}.md"
    printf '\n# Review Request\n\n'
    cat
}

# Kill every process left in the reviewer's process group.
kill_group() {
    # The group is usually already empty; a failed kill is expected and safe.
    kill -"$1" -- "-${reviewer_pid}" 2>/dev/null || true
}

# Stop the watchdog and its sleep so no timer outlives the wrapper.
stop_watchdog() {
    local -a children=()
    mapfile -t children < <(pgrep -P "${watchdog_pid}" || true) # None once it fired.
    kill "${watchdog_pid}" "${children[@]}" 2>/dev/null || true
}

# shellcheck disable=SC2317 # Invoked via trap.
on_signal() {
    stop_watchdog
    kill_group TERM
    sleep 1
    kill_group KILL
    echo "$1" >"${result_dir}/exit_code"
    exit "$1"
}

# Run a command in its own process group with a deadline. The watchdog lives
# outside that group, so it can kill the whole group (including descendants
# that ignore TERM) and the wrapper can still report the timeout as 124.
run_in_group() {
    local stdout_file="$1" status=0
    shift

    setsid "$@" <"${result_dir}/prompt.md" >"${stdout_file}" 2>"${result_dir}/stderr.log" &
    reviewer_pid=$!
    trap 'on_signal 130' INT
    trap 'on_signal 143' TERM

    (
        sleep "${TIMEOUT}"
        touch "${result_dir}/timed_out"
        kill_group TERM
        sleep 10
        kill_group KILL
    ) &
    watchdog_pid=$!

    wait "${reviewer_pid}" || status=$?
    stop_watchdog
    kill_group KILL
    trap - INT TERM

    if [ -e "${result_dir}/timed_out" ]; then
        rm -f "${result_dir}/timed_out"
        return 124
    fi
    return "${status}"
}

run_reviewer() {
    local reviewer="$1"

    case "${reviewer}" in
        codex)
            run_in_group "${result_dir}/cli.log" \
                codex exec -c 'approval_policy="never"' \
                --sandbox read-only \
                --ephemeral \
                --output-last-message "${result_dir}/review.md" \
                -
            ;;
        claude)
            run_in_group "${result_dir}/review.md" \
                claude -p \
                --tools "Read,Grep,Glob,Bash" \
                --allowedTools "Read,Grep,Glob,Bash" \
                --no-session-persistence \
                --output-format text
            ;;
    esac
}

main() {
    local reviewer="" review_type="" script_dir status

    while [ "$#" -gt 0 ]; do
        case "$1" in
            --reviewer)
                reviewer="${2:-}"
                shift 2 || usage
                ;;
            --type)
                review_type="${2:-}"
                shift 2 || usage
                ;;
            *) usage ;;
        esac
    done
    case "${reviewer}" in codex | claude) ;; *) usage ;; esac
    case "${review_type}" in plan | implementation) ;; *) usage ;; esac

    if [ -n "${CROSS_REVIEW_ACTIVE:-}" ]; then
        echo "Error: cross-review is already active; refusing recursive invocation." >&2
        exit 3
    fi
    if ! command -v "${reviewer}" >/dev/null 2>&1; then
        echo "Error: ${reviewer} CLI is not installed." >&2
        exit 127
    fi

    script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
    cd "${script_dir}/../.."

    result_dir="$(mktemp -d "${TMPDIR:-/tmp}/cross-review.XXXXXX")"
    echo "${result_dir}"
    build_prompt "${script_dir}/cross-review-prompts" "${review_type}" >"${result_dir}/prompt.md"

    export CROSS_REVIEW_ACTIVE=1
    status=0
    run_reviewer "${reviewer}" || status=$?

    if [ "${status}" -ne 0 ]; then
        echo "Error: ${reviewer} exited with status ${status}; see ${result_dir}/stderr.log" >&2
    elif [ ! -s "${result_dir}/review.md" ]; then
        echo "Error: ${reviewer} produced an empty review; see ${result_dir}/stderr.log" >&2
        status=4
    fi
    # Written last: its presence marks the review as finished.
    echo "${status}" >"${result_dir}/exit_code"
    exit "${status}"
}

main "$@"
