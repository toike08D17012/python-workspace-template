#!/usr/bin/env bash

# Print how much of the Claude subscription quota is used and left, like /usage
# in Claude Code. It reads the OAuth token Claude Code stores locally and calls
# the same usage endpoint. The endpoint is undocumented and may change.

set -euo pipefail

readonly credentials_file="${CLAUDE_CONFIG_DIR:-${HOME}/.claude}/.credentials.json"
readonly usage_url="https://api.anthropic.com/api/oauth/usage"

require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "error: $1 is required" >&2
        exit 1
    fi
}

fetch_usage() {
    local token
    token="$(jq -r '.claudeAiOauth.accessToken // empty' "${credentials_file}")"
    if [[ -z "${token}" ]]; then
        echo "error: no access token in ${credentials_file}; log in with claude" >&2
        exit 1
    fi

    # Pass the header on stdin so the token does not appear in the process list.
    printf 'Authorization: Bearer %s\n' "${token}" |
        curl -fsS "${usage_url}" -H @- -H "anthropic-beta: oauth-2025-04-20"
}

print_usage() {
    local label used resets_at reset_local
    jq -r '
        [
            ["5-hour", .five_hour],
            ["7-day", .seven_day],
            ["7-day Opus", .seven_day_opus],
            ["7-day Sonnet", .seven_day_sonnet]
        ][]
        | select(.[1] != null)
        | [.[0], (.[1].utilization | floor), (.[1].resets_at // "-")]
        | @tsv
    ' | while IFS=$'\t' read -r label used resets_at; do
        reset_local="-"
        if [[ "${resets_at}" != "-" ]]; then
            reset_local="$(date -d "${resets_at}" '+%m/%d %H:%M')"
        fi
        printf '%-13s used %3d%%  left %3d%%  resets %s\n' \
            "${label}" "${used}" "$((100 - used))" "${reset_local}"
    done
}

main() {
    require_command curl
    require_command jq

    if [[ ! -f "${credentials_file}" ]]; then
        echo "error: ${credentials_file} not found; log in with claude" >&2
        exit 1
    fi

    local response
    if ! response="$(fetch_usage)"; then
        echo "error: failed to fetch usage; run claude once to refresh the login" >&2
        exit 1
    fi

    print_usage <<<"${response}"
}

main "$@"
