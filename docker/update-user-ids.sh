#!/usr/bin/env bash
set -euo pipefail

main() {
    local new_uid="$1" new_gid="$2"
    if [[ ! "${new_uid}" =~ ^[1-9][0-9]*$ || ! "${new_gid}" =~ ^[1-9][0-9]*$ ]]; then
        echo "Expected a positive UID and GID for kujira." >&2
        return 1
    fi

    local old_uid old_gid
    old_uid=$(id -u kujira)
    old_gid=$(id -g kujira)
    if [[ "${old_uid}" == "${new_uid}" && "${old_gid}" == "${new_gid}" ]]; then
        return
    fi

    local home_dir mount_path
    IFS=: read -r _ _ _ _ _ home_dir _ < <(getent passwd kujira)
    local -a mount_filter=()
    # Bind mounts can share the same device number as their parent.
    while read -r _ _ _ _ mount_path _; do
        printf -v mount_path '%b' "${mount_path}"
        if [[ "${mount_path}" == "${home_dir}" || "${home_dir}" == "${mount_path}/"* ]]; then
            echo "Cannot update kujira ownership with its home directory mounted." >&2
            return 1
        fi
        if [[ "${mount_path}" == "${home_dir}/"* ]]; then
            mount_path=${mount_path//\\/\\\\}
            mount_path=${mount_path//\*/\\*}
            mount_path=${mount_path//\?/\\?}
            mount_path=${mount_path//\[/\\[}
            mount_filter+=(-path "${mount_path}" -prune -o)
        fi
    done </proc/self/mountinfo

    local temporary_home
    temporary_home=$(mktemp -d)
    # usermod can recursively change ownership inside the account's current home.
    usermod -d "${temporary_home}" kujira
    if [[ "${old_uid}" != "${new_uid}" ]]; then
        usermod -u "${new_uid}" kujira
    fi
    if [[ "${old_gid}" != "${new_gid}" ]]; then
        if getent group "${new_gid}" >/dev/null; then
            usermod -g "${new_gid}" kujira
        else
            groupmod -g "${new_gid}" "$(id -gn kujira)"
        fi
    fi
    usermod -d "${home_dir}" kujira
    rmdir "${temporary_home}"

    if [[ "${old_uid}" != "${new_uid}" ]]; then
        find "${home_dir}" -xdev "${mount_filter[@]}" -uid "${old_uid}" -exec chown -h "${new_uid}" {} +
    fi
    if [[ "${old_gid}" != "${new_gid}" ]]; then
        find "${home_dir}" -xdev "${mount_filter[@]}" -gid "${old_gid}" -exec chgrp -h "${new_gid}" {} +
    fi
}

main "$@"
