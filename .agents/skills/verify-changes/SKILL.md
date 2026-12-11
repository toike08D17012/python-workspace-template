---
name: verify-changes
description: Select and run repository checks after a change or when asked to run tests, type checks, lint, or formatting. Use repository wrappers, preserve requested scope, and distinguish checks from authorized automatic fixes.
---

# Verify Changes

Run wrappers from the repository root. Use read-only modes by default. Use modes that write files only when authorized, and inspect the resulting diff. Preserve explicit arguments and targets. For change verification, select the narrowest relevant checks based on affected behavior and files. For a standalone command with no explicit scope, use the wrapper default. For standalone Ruff formatting without a target, use `.`.

| Purpose | Wrapper and mode |
| --- | --- |
| Python tests | `./scripts/pre-commit/pytest.sh [args ...]`. Pytest exit code 5 is mapped to success by the wrapper. Report that no tests were collected when this occurs. |
| Python type checks | `./scripts/pre-commit/mypy.sh [args ...]` |
| Python lint | `./scripts/pre-commit/ruff-check.sh [args ...]`. Use `--fix` only for authorized changes. Require explicit authorization for `--unsafe-fixes`. |
| Python formatting | `./scripts/pre-commit/ruff-format.sh --check [targets ...]` for verification. Use `--diff` when requested and write mode only when formatting is authorized. |
| Shell lint and formatting | `./scripts/pre-commit/shell-check.sh` and `./scripts/pre-commit/shell-format.sh` as applicable. Shell formatting writes files. Run it only when authorized and supply affected files for scoped work. |
| Broad verification | `./scripts/pre-commit/checks.sh` when the change warrants repository-wide checks. |

Use the wrapper's environment. If a wrapper exists without execute permission, invoke it with `bash`. Report missing dependencies, configuration failures, and wrapper failures separately from code diagnostics. Follow an explicitly requested alternative execution method where applicable.

Expand checks when changes affect shared APIs, multiple modules, project configuration, build or distribution behavior, or security-sensitive code. After correcting a failure, rerun the smallest affected check. Return to the original scope when needed to establish the requested result. Repeat successful checks only when relevant files or configuration change or when the previous run did not cover the final state. Report commands, outcomes, and why any relevant checks were skipped.
