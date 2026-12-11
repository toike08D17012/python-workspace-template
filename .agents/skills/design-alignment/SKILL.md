---
name: design-alignment
description: >
  Align with the user on goals, scope, and major design
  decisions before implementation when material
  ambiguity, architectural trade-offs, or significant
  risk requires human input. Skip routine and already
  agreed implementation decisions.
---

# Design Alignment

## Objective

Establish agreement on what to build and the major
design direction, not on detailed implementation steps.

Optimize for decision quality and minimal user effort.

## 1. Understand the context

- Inspect only the repository context necessary to
  understand the requested change.
- Identify the goal, expected behavior, constraints,
  and existing architectural decisions.
- Distinguish confirmed requirements from assumptions.
- Reuse existing research and documentation.

## 2. Identify material decisions

Determine whether unresolved decisions would
significantly affect:

- User-visible behavior or project scope.
- Architecture or component responsibilities.
- External interfaces or compatibility.
- Data integrity, operational risk, or reversibility.

Resolve routine implementation details independently.

If no material decision requires user input, return
to autonomous implementation without waiting.

## 3. Present a concise alignment summary

Present the following directly in the conversation,
in Japanese unless otherwise requested:

- Goal: what will be achieved.
- Scope: what is included and excluded.
- Approach: the proposed high-level design.
- Success criteria: how the result will be evaluated.
- Decisions: unresolved choices requiring user input.

Include alternatives only when they represent
meaningful trade-offs. Recommend one and explain why.

Aim for 150-300 Japanese characters for ordinary
decisions. Expand only when necessary.

Do not include file-by-file changes, function
signatures, detailed implementation steps, or
exhaustive test plans unless requested.

## 4. Resolve and proceed

- Wait for user input only when a material decision
  remains unresolved.
- Ask focused questions rather than requesting
  generic approval of an entire plan.
- Once aligned, return to autonomous implementation
  in the same session.
- Do not ask for repeated approval of settled decisions.
- Revisit alignment only if new evidence materially
  changes the agreed direction.

## 5. Artifact policy

Do not create a Markdown report by default.

Persist the agreed direction only when explicitly
requested or necessary for cross-session continuity
or agent handoffs.

Use subagents only when independent investigation
would materially improve a major decision.
