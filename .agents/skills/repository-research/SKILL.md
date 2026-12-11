---
name: repository-research
description: Investigate a repository question with evidence or create and refresh a repository overview. Use when findings are the deliverable, such as explaining behavior, diagnosing a bug, mapping impact, or documenting the main entry points.
---

# Repository Research

Keep investigation read-only apart from requested or warranted research artifacts. Use the smallest investigation that answers the question.

## Focused investigation

1. Identify the question and the decision the answer should support.
2. Use existing reports for navigation. Verify important claims against current source, callers, tests, and configuration.
3. Run a safe, targeted diagnostic only when it resolves an important uncertainty. Distinguish configured commands from commands actually run.
4. Lead with the answer. Cite relevant paths and symbols, distinguish facts from inferences, and identify material unknowns.
5. Answer in the conversation by default. Use [the research template](templates/report-template.md) under `docs/agent-reports/research/<topic-slug>.md` when requested or when persistent findings support a later plan or handoff. Refresh an existing report on the same topic when appropriate.

## Repository overview

- Inspect the README, entry points, project metadata, tests, and relevant build and CI configuration. Cover the project's purpose, key paths, main flow, and source-supported commands.
- When refreshing an overview, compare with the recorded baseline where available and update affected sections. Identify facts you could not verify.
- Use [the overview template](templates/repository-overview.md) for `docs/agent-reports/repository-overview.md`. Record the investigation date and inspected revision when available.

Delegate only when a bounded independent question materially improves accuracy or speed. Use `repository-investigator` when available and supply the question, scope, and expected evidence. Reuse verified findings in any follow-up plan. Follow the repository language policy for answers and artifacts.
