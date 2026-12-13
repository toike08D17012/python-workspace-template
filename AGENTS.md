# AGENTS.md

## 1. Project Overview

This repository is primarily a Python project with Markdown documentation and shell scripts.

Before changing files, inspect the relevant implementation, tests, scripts, documentation, and configuration. Follow existing architecture and prefer small, focused changes.

## 2. Source of Truth

Use repository files as the source of truth:

- `pyproject.toml` for Python dependencies, tooling, and packaging
- existing source files and tests for implementation and behavior
- existing scripts, CI, pre-commit, README, and docs for workflows and user-facing behavior

If this document conflicts with tool configuration, prefer the tool configuration and report the inconsistency.

## 3. Language-Specific Instructions

Language-specific instructions are stored under `.agents/instructions`.

Before editing matching files, read only the relevant instruction file:

- Python / `pyproject.toml` / tests: `.agents/instructions/python.md`
- Markdown: `.agents/instructions/markdown.md`
- Shell scripts: `.agents/instructions/shell.md`

Do not edit instruction files unless explicitly requested.

## 4. General Development Principles

- Inspect relevant files before editing.
- Prefer existing patterns, utilities, naming, and architecture.
- Implement the simplest design that satisfies confirmed requirements.
- Do not add abstractions, extension points, configuration, or defensive branches for hypothetical future needs.
- Prefer direct control flow and existing utilities. Introduce a new abstraction only when it represents a distinct responsibility or removes concrete repetition without hiding behavior.
- Keep changes, changed files, and public surface area minimal and focused.
- Split files by cohesive responsibility when extraction makes the code easier to understand and review. Do not split files to meet arbitrary line or function counts.
- Validate external inputs and required invariants at clear boundaries. Do not repeat equivalent checks across trusted internal layers without a specific failure mode.
- Preserve public APIs unless a breaking change is explicitly requested.
- Do not make unrelated refactors, file moves, or formatting-only changes.
- Do not weaken lint, type-check, test, CI, or test coverage to make checks pass.

## 5. Dependency and Tooling Policy

- Do not add dependencies, tools, formatters, linters, frameworks, or package managers unless necessary and justified.
- Prefer the standard library, existing dependencies, and repository-defined workflows.
- When dependencies change, update the appropriate project configuration.

## 6. Task Execution and Decision Policy

- Default to autonomous execution. Inspect relevant
  context, plan as needed, implement, and validate.
- Scale planning effort to uncertainty, risk, and
  complexity. Use internal task tracking when useful.
- Do not require user approval solely because a task
  is complex or spans multiple files.
- Make reasonable, reversible implementation
  decisions independently.

### Human Alignment

Clarify decisions that materially affect scope, expected behavior,
architecture, external compatibility, data integrity, or reversibility
when the request and existing design leave them unresolved.

Explain the decision, recommend an approach, and present alternatives
when their trade-offs matter. Pause only the affected work while waiting
for a necessary decision. Continue autonomously once it is resolved.

### Planning Artifacts

Use `implementation-plan` when the plan is a deliverable or a substantial
change needs an executable handoff plan.

### Subagent Delegation

- Delegate non-trivial research, implementation, review, and verification by default. Handle localized, low-risk work directly when delegation adds little value. Use a single subagent when keeping detailed exploration, trial and error, or logs out of the main context is valuable.
- The main agent owns user communication, requirements, design decisions, approvals, integration, and final correctness. Each subagent works within the assigned scope and escalates material decisions to the main agent.
- Reuse repository roles and skills where they fit. Use native general-purpose subagents for implementation and verification when a specialized role is unnecessary.
- Give each subagent the objective, relevant requirements and decisions, scope and permitted edits, applicable rules and skills, expected output, and completion criteria. Pass only the context needed for the task. Request concise findings or changes with evidence, checks and outcomes, gaps, and decisions to escalate. Reuse the returned evidence in later stages.
- Run independent tasks in parallel, with up to three active subagents by default. Define non-overlapping ownership before parallel edits and check semantic dependencies and shared resources. Protect existing changes. Use a separate worktree or run sequentially when shared edits cannot be coordinated safely. Limit resource-intensive checks separately.
- Keep native delegation one level deep. The existing `external-reviewer` may invoke the cross-review wrapper once per assigned review. Review-only sessions must follow their review prompt without spawning agents or invoking another cross-review.
- If delegation is unavailable, proceed directly where feasible. Report any missing independent review or other material gap.
- Apply the existing planning, approval, and review requirements when delegating. Verify the integrated changes and rerun affected checks after fixes.

## 7. Validation

Use `verify-changes` after edits and for explicit validation requests.

### Implementation Review

Use `implementation-review` for explicit review requests and after
substantive changes that warrant semantic review.

## 8. Security and Secrets

- Do not hard-code or expose secrets, credentials, tokens, private keys, local environment files, or machine-specific configuration.
- Use environment variables or existing configuration mechanisms for sensitive values.
- Be careful when printing logs, environment variables, command output, or configuration values.

## 9. Language Policy

- Use Japanese for user-facing communication, including progress updates and final responses, unless otherwise requested.
- Write final plan, research, and repository-overview artifacts in Japanese unless the user explicitly requests another language. This includes files under `docs/agent-reports/plans/`, files under `docs/agent-reports/research/`, and `docs/agent-reports/repository-overview.md`.
- Use English for repository-facing and agent-facing text that is not a final artifact, including code comments, docstrings, test names, commit messages, agent instructions, skill instructions, subagent prompts and responses, investigation notes, TODO lists, checklists, and handoff notes.
- Use English for all main-agent/subagent communication, including delegated prompts, intermediate reports, review notes, and handoff material.
- Follow the existing language style of user-facing documentation.
- Keep agent-facing notes concise and avoid repeating instructions already defined in this file or in language-specific instruction files.
- Prefer English for private reasoning where possible. Do not expose private chain-of-thought. When explaining decisions, provide a concise Japanese summary of the rationale, evidence, changes made, and validation results.
