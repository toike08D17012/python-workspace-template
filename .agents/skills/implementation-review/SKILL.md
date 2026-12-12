---
name: implementation-review
description: Review an implementation against requirements, existing behavior, and test coverage. Use for explicit review requests or after substantive changes where semantic review adds value beyond automated checks.
---

# Implementation Review

1. Self-review localized changes before reporting completion. Read the requirements, relevant diff and callers, and available validation results. Use prior design decisions when available.
2. Check requirement coverage, correctness, regressions, edge cases, and test adequacy. Consider security, data integrity, and compatibility where the change touches them.
3. Prefer independent review by `code-reviewer` or another available reviewer for consequential risks. Supply the base or working-tree scope, relevant paths, and the requirements. A reviewer with Git access can fetch the diff in that scope; provide it separately when Git access is unavailable. Ask for concrete evidence. Verify findings before acting on them.
   - Use `external-reviewer` for a cross-agent review of important design decisions, high-risk changes, or when explicitly requested. Run at most 2 external reviews per phase.
   - If the external review fails, returns no verdict, or reports `REVIEW_INCOMPLETE`, state that explicitly and fall back to `code-reviewer`. Never treat a failed or incomplete review as an approval.
4. For review-only requests, report actionable findings in severity order with file and line, evidence, and impact. State when no substantive findings were found and report consequential verification gaps.
5. When implementation or fixes are authorized, correct confirmed findings in scope and rerun the affected checks. Report the resulting behavior, verification, and material limitations.
