#!/usr/bin/env bash

set -euo pipefail

main() {
    if ! command -v python3 >/dev/null 2>&1; then
        echo "error: python3 is required on PATH" >&2
        return 1
    fi
    exec python3 - <<'PY'
import json
import signal
import subprocess
import sys
from datetime import datetime, timezone
from typing import Any


def time_out(_signum: int, _frame: object) -> None:
    raise TimeoutError("Codex app-server did not respond within 20 seconds")


def request(server: subprocess.Popen[str], message: dict[str, Any]) -> dict[str, Any]:
    assert server.stdin is not None and server.stdout is not None
    server.stdin.write(json.dumps(message) + "\n")
    server.stdin.flush()
    if "id" not in message:
        return {}

    for line in server.stdout:
        response = json.loads(line)
        if response.get("id") != message["id"]:
            continue
        if "error" in response:
            raise RuntimeError(f"{message['method']} failed; check your Codex CLI version and ChatGPT login")
        return response["result"]
    raise RuntimeError("Codex app-server exited before responding")


def read_limits() -> dict[str, Any]:
    with subprocess.Popen(
        ["codex", "app-server"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        encoding="utf-8",
    ) as server:
        signal.signal(signal.SIGALRM, time_out)
        signal.alarm(20)
        try:
            request(server, {
                "id": 1,
                "method": "initialize",
                "params": {"clientInfo": {"name": "codex_usage", "title": "Codex Usage", "version": "1.0.0"}},
            })
            request(server, {"method": "initialized"})
            return request(server, {"id": 2, "method": "account/rateLimits/read"})
        finally:
            signal.alarm(0)
            server.kill()


WINDOW_LABELS = {300: "5-hour", 10080: "7-day"}


def print_limits(result: dict[str, Any]) -> None:
    buckets = result.get("rateLimitsByLimitId") or {"codex": result["rateLimits"]}
    rows = []
    for limit_id, bucket in buckets.items():
        for kind in ("primary", "secondary"):
            window = bucket.get(kind)
            if window is None:
                continue
            # Same line format as claude-usage.sh.
            used = int(window["usedPercent"])
            minutes = window.get("windowDurationMins")
            label = WINDOW_LABELS.get(minutes, f"{minutes} min" if minutes is not None else kind)
            if limit_id != "codex":
                label = f"{label} {limit_id}"
            resets_at = window.get("resetsAt")
            reset = "-"
            if resets_at is not None:
                reset = datetime.fromtimestamp(resets_at, timezone.utc).astimezone().strftime("%m/%d %H:%M")
            rows.append(f"{label:<13} used {used:3d}%  left {100 - used:3d}%  resets {reset}")
    if not rows:
        raise RuntimeError("No Codex usage windows are available for this account")
    print("\n".join(rows))


try:
    print_limits(read_limits())
except FileNotFoundError:
    sys.exit("error: codex is required on PATH")
except (RuntimeError, TimeoutError) as error:
    sys.exit(f"error: {error}")
except (OSError, ValueError, KeyError, TypeError, AttributeError, OverflowError):
    sys.exit("error: could not read Codex usage from app-server")
PY
}

main "$@"
