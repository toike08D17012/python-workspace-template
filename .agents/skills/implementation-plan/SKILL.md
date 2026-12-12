---
name: implementation-plan
description: Prepare a repository-grounded design or executable implementation plan when requested or needed for a substantial handoff. Identify affected behavior, change locations, implementation order, and how to verify the result.
---

# Implementation Plan

1. Identify the goal, constraints, expected behavior, and success criteria. Read existing research first and inspect relevant source, callers, tests, and configuration to resolve important gaps.
2. Compare approaches when they differ materially in scope, compatibility, operational risk, or reversibility. Recommend one and explain its trade-offs. Resolve routine choices independently and follow the decision policy in `AGENTS.md` for material unresolved decisions.
3. For a request about direction, present the proposed approach, trade-offs, and decisions to resolve. For an executable plan, include confirmed change locations, ordered steps, and validation targets with expected outcomes. Distinguish proposed paths and commands from verified ones.
4. Include migration, rollback, failure paths, and broader checks when the change warrants them. Use `repository-investigator` for bounded independent research or `code-reviewer` for consequential plan risks when available and separate work adds value. Use `external-reviewer` for a cross-agent plan review of important design decisions, high-risk plans, or when explicitly requested, at most 2 times per plan. If it fails or reports `REVIEW_INCOMPLETE`, state that and fall back to `code-reviewer`; never treat it as an approval.
5. Keep the plan in the conversation unless persistence is requested or needed for continuity or handoff. For a saved plan, use [the plan template](templates/implementation-plan.md) under `docs/agent-reports/plans/YYYY-MM-DD-<short-topic>-implementation-plan.md`. Follow the repository language policy.

A planning-only request ends with the requested plan or design direction. When the request includes implementation, proceed once any material decisions requiring user input have been resolved.
