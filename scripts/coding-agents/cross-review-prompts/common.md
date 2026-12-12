# Review-only Session

This session is an independent review session, not a normal implementation session.
Another coding agent requested this review. You do not share its conversation;
the review request below is your only source for requirements and approved decisions.

- Apply repository conventions (such as `AGENTS.md` and `.agents/instructions/`) when evaluating the review target.
- Do not execute the normal development workflow.
- Do not invoke implementation or review skills.
- Do not spawn subagents or delegate the review.
- Do not modify repository files, the Git index, or refs. Use only read-only commands.
- Inspect the repository yourself to verify claims; do not trust the request blindly.
- Return review findings only.
- Report `REVIEW_INCOMPLETE` if the required review context cannot be accessed.

## Output Format

Respond in English using exactly this Markdown structure:

```markdown
## Verdict
<APPROVED | CHANGES_REQUIRED | NEEDS_CLARIFICATION | REVIEW_INCOMPLETE>

## Findings
### [HIGH|MEDIUM|LOW] Finding title
- Location: path/to/file:line
- Issue: ...
- Impact: ...
- Recommendation: ...

## Verification Gaps
- ...
```

- `APPROVED`: no findings that require changes.
- `CHANGES_REQUIRED`: at least one finding should be fixed.
- `NEEDS_CLARIFICATION`: requirements or design decisions must be confirmed first.
- `REVIEW_INCOMPLETE`: missing context or permissions prevented a complete review.

Order findings by severity. Write "None" under Findings when there are no substantive findings.
