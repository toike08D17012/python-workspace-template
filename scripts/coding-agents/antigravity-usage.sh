#!/usr/bin/env bash

set -euo pipefail

main() {
    if ! command -v python3 >/dev/null 2>&1; then
        echo "error: python3 is required on PATH" >&2
        return 1
    fi
    exec python3 - <<'PY'
import json
import subprocess
import sys
from datetime import datetime, timezone
from typing import Any

WINDOW_LABELS = {"weekly": "7-day"}


def read_usage() -> dict[str, Any]:
    try:
        completed = subprocess.run(
            ["agy", "usage", "--json"],
            capture_output=True,
            encoding="utf-8",
            timeout=20,
            check=False,
        )
    except FileNotFoundError:
        raise RuntimeError("agy is required on PATH") from None
    except subprocess.TimeoutExpired:
        raise RuntimeError("agy usage did not respond within 20 seconds") from None

    if completed.returncode != 0:
        raise RuntimeError("agy usage failed; check your Antigravity CLI version and login")

    payload = json.loads(completed.stdout)
    if not isinstance(payload, dict) or payload.get("status") != "SUCCESS":
        raise RuntimeError("agy usage returned an unsuccessful status; check your login")

    command = payload.get("command")
    if not isinstance(command, dict) or command.get("name") != "usage":
        raise RuntimeError("unexpected response from agy usage")

    data = command.get("data")
    if not isinstance(data, dict):
        raise RuntimeError("unexpected response from agy usage")
    return data


def format_reset(resets_at: object) -> str:
    if not isinstance(resets_at, str) or not resets_at:
        return "-"
    parsed = datetime.fromisoformat(resets_at.replace("Z", "+00:00"))
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.astimezone().strftime("%m/%d %H:%M")


def print_usage(data: dict[str, Any]) -> None:
    groups = data.get("groups")
    if not isinstance(groups, list):
        raise RuntimeError("unexpected response from agy usage")

    multiple_groups = len(groups) > 1
    rows: list[str] = []
    for group in groups:
        if not isinstance(group, dict):
            continue
        group_name = group.get("name")
        buckets = group.get("buckets")
        if not isinstance(buckets, list):
            continue
        for bucket in buckets:
            if not isinstance(bucket, dict):
                continue
            remaining = bucket.get("remaining_fraction")
            if isinstance(remaining, bool) or not isinstance(remaining, (int, float)):
                continue
            # Match agy usage's rounded remaining percentage while keeping used + left == 100.
            # This differs from claude-usage.sh (floor) and codex-usage.sh (int) on used percent.
            left = max(0, min(100, round(remaining * 100)))
            used = 100 - left
            window = bucket.get("window")
            if isinstance(window, str) and window:
                label = WINDOW_LABELS.get(window, window)
            else:
                fallback = bucket.get("name") or bucket.get("id") or "quota"
                label = str(fallback)
            if multiple_groups and isinstance(group_name, str) and group_name:
                label = f"{label} {group_name}"
            reset = format_reset(bucket.get("reset_time"))
            # Same line format as claude-usage.sh and codex-usage.sh.
            rows.append(f"{label:<13} used {used:3d}%  left {left:3d}%  resets {reset}")

    if not rows:
        raise RuntimeError("No Antigravity usage windows are available for this account")
    print("\n".join(rows))


try:
    print_usage(read_usage())
except RuntimeError as error:
    sys.exit(f"error: {error}")
except (OSError, ValueError, KeyError, TypeError, AttributeError, OverflowError):
    sys.exit("error: could not read Antigravity usage from agy")
PY
}

main "$@"
