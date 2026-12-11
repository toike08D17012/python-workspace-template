---
name: implementation-review
description: >
  Review completed implementations against user
  requirements, architectural constraints, and
  correctness expectations. Use after substantive
  changes where semantic review adds value beyond
  automated validation.
---

# Implementation Review

## Objective

Ensure that the implementation satisfies the user's
intent and maintains repository quality.

Prioritize substantive issues over stylistic preferences.

## 1. Establish review context

Identify:

- Original requirements and success criteria.
- Agreed design decisions and constraints.
- Relevant changes and affected behavior.
- Existing validation results.

Do not require a standalone implementation plan.

## 2. Select review depth

Use self-review for localized, low-risk changes.

Use an independent reviewer subagent when changes
involve significant behavioral, architectural,
correctness, or operational risks.

If no reviewer subagent is available, perform the
review directly.

## 3. Review the implementation

Evaluate:

- Requirement coverage and correctness.
- Architectural consistency.
- Bugs, regressions, and edge cases.
- Unnecessary complexity and duplication.
- Adequacy and correctness of tests.
- Security and data integrity where relevant.

Focus on actionable findings supported by evidence.

Do not duplicate checks already covered by automated
validation unless their results are questionable.

## 4. Resolve findings

- Evaluate each finding independently.
- Fix confirmed issues within the agreed scope.
- Do not blindly apply reviewer suggestions.
- Avoid unrelated refactoring and speculative changes.
- Escalate only unresolved material design decisions
  to the user.

## 5. Revalidate

Run relevant validation after corrections.

Repeat the review only when substantive corrections
or unresolved risks justify another pass.

Do not continue reviewing solely to achieve a
finding-free report.

## 6. Report completion

Summarize:

- Implemented behavior.
- Validation performed.
- Significant issues found and resolved.
- Remaining risks or limitations.

Do not create a standalone review report unless
explicitly requested.
