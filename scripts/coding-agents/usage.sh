#!/usr/bin/env bash

# Print the remaining quota of Claude, Codex, and Antigravity.
# Default output stays compact for coding agents; pass --pretty for a human-friendly view.
# Keeps going when one of them fails and exits non-zero at the end.

set -euo pipefail

show_help() {
    cat <<'EOF'
Usage: usage.sh [--pretty]

Show the remaining quota of Claude, Codex, and Antigravity.

Options:
  --pretty    Display progress bars, colors (on a TTY unless NO_COLOR is set),
              and reset countdowns
  -h, --help  Show this help message
EOF
}

run_plain() {
    local script_dir="$1"
    local status=0

    echo "[Claude]"
    "${script_dir}/claude-usage.sh" || status=1
    echo
    echo "[Codex]"
    "${script_dir}/codex-usage.sh" || status=1
    echo
    echo "[Antigravity]"
    "${script_dir}/antigravity-usage.sh" || status=1

    return "${status}"
}

run_pretty() {
    local script_dir="$1"
    if ! command -v python3 >/dev/null 2>&1; then
        echo "error: python3 is required on PATH for --pretty" >&2
        return 1
    fi

    exec python3 - "${script_dir}" <<'PY'
import os
import re
import subprocess
import sys
from datetime import datetime, timedelta
from pathlib import Path

BAR_WIDTH = 20
LINE_RE = re.compile(
    r"^(?P<label>.+?)\s+used\s+(?P<used>\d+)%\s+left\s+(?P<left>\d+)%\s+resets\s+(?P<reset>.+)$"
)
RESET_RE = re.compile(r"^(?P<month>\d{2})/(?P<day>\d{2}) (?P<hour>\d{2}):(?P<minute>\d{2})$")

PROVIDERS = [
    ("Claude", "claude-usage.sh"),
    ("Codex", "codex-usage.sh"),
    ("Antigravity", "antigravity-usage.sh"),
]

USE_COLOR = sys.stdout.isatty() and not os.environ.get("NO_COLOR")


def style(text: str, code: str) -> str:
    if not USE_COLOR:
        return text
    return f"\033[{code}m{text}\033[0m"


def color_for_used(used: int) -> str:
    if used >= 90:
        return "31"
    if used >= 70:
        return "33"
    return "32"


def format_countdown(reset_str: str, now: datetime) -> str:
    match = RESET_RE.match(reset_str)
    if match is None:
        return ""
    month = int(match.group("month"))
    day = int(match.group("day"))
    hour = int(match.group("hour"))
    minute = int(match.group("minute"))

    try:
        target = datetime(now.year, month, day, hour, minute, tzinfo=now.tzinfo)
    except ValueError:
        target = None

    if target is None or target < now - timedelta(days=1):
        try:
            target = datetime(now.year + 1, month, day, hour, minute, tzinfo=now.tzinfo)
        except ValueError:
            return ""

    total_minutes = int((target - now).total_seconds() // 60)
    if total_minutes < 0:
        return ""
    if total_minutes < 60:
        return f"({total_minutes}m)"
    if total_minutes < 24 * 60:
        hours, minutes = divmod(total_minutes, 60)
        return f"({hours}h {minutes}m)"
    days, rem_minutes = divmod(total_minutes, 24 * 60)
    return f"({days}d {rem_minutes // 60}h)"


def render_bar(used: int) -> str:
    filled = max(0, min(BAR_WIDTH, round(used / 100 * BAR_WIDTH)))
    empty = BAR_WIDTH - filled
    return style("█" * filled, color_for_used(used)) + style("░" * empty, "2")


def main() -> int:
    script_dir = Path(sys.argv[1])
    now = datetime.now().astimezone()
    status = 0
    sections: list[tuple[str, int, list[tuple[str, object]], str]] = []
    label_width = 6

    for title, filename in PROVIDERS:
        completed = subprocess.run(
            [str(script_dir / filename)],
            capture_output=True,
            encoding="utf-8",
            check=False,
        )
        if completed.returncode != 0:
            status = 1
        entries: list[tuple[str, object]] = []
        for raw_line in completed.stdout.splitlines():
            line = raw_line.strip()
            if not line:
                continue
            match = LINE_RE.match(line)
            if match is None:
                entries.append(("raw", line))
                continue
            label = match.group("label").strip()
            label_width = max(label_width, len(label))
            entries.append(
                (
                    "row",
                    (
                        label,
                        int(match.group("used")),
                        int(match.group("left")),
                        match.group("reset").strip(),
                    ),
                )
            )
        sections.append((title, completed.returncode, entries, completed.stderr.strip()))

    rule_width = 78
    for _title, _rc, entries, _err in sections:
        for kind, payload in entries:
            if kind == "raw":
                assert isinstance(payload, str)
                rule_width = max(rule_width, 2 + len(payload))
                continue
            assert isinstance(payload, tuple)
            label, used, left, reset = payload
            countdown = format_countdown(reset, now)
            reset_plain = f"resets {reset}" + (f" {countdown}" if countdown else "")
            plain = f"  {label:<{label_width}}  {'█' * BAR_WIDTH} {used:3d}% used · {left:3d}% left  {reset_plain}"
            rule_width = max(rule_width, len(plain))

    rule = style("─" * rule_width, "2")
    for idx, (title, returncode, entries, stderr) in enumerate(sections):
        if idx > 0:
            print()
        print(style(title, "1"))
        print(rule)
        if returncode != 0:
            error_text = stderr or f"error: exited with status {returncode}"
            for line in error_text.splitlines():
                print(f"  {style(line, '31')}")
            continue
        for kind, payload in entries:
            if kind == "raw":
                assert isinstance(payload, str)
                print(f"  {payload}")
                continue
            assert isinstance(payload, tuple)
            label, used, left, reset = payload
            bar = render_bar(used)
            used_text = style(f"{used:3d}%", color_for_used(used))
            left_text = f"{left:3d}%"
            countdown = format_countdown(reset, now)
            countdown_text = f" {style(countdown, '2')}" if countdown else ""
            print(
                f"  {label:<{label_width}}  {bar} {used_text} used · {left_text} left  "
                f"resets {reset}{countdown_text}"
            )

    return status


sys.exit(main())
PY
}

main() {
    local script_dir mode="plain"
    script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

    while (($# > 0)); do
        case "$1" in
            --pretty)
                mode="pretty"
                ;;
            -h | --help)
                show_help
                return 0
                ;;
            *)
                echo "error: unknown option: $1" >&2
                show_help >&2
                return 2
                ;;
        esac
        shift
    done

    if [[ "${mode}" == "pretty" ]]; then
        run_pretty "${script_dir}"
    else
        run_plain "${script_dir}"
    fi
}

main "$@"
