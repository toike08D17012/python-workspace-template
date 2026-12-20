---
name: agent-usage
description: Show the current Claude Code, OpenAI Codex, and Antigravity (agy) subscription usage, remaining quota, and reset times together. Use when asked about any of these agents' quota, usage limits, or reset times.
---

# Show Claude, Codex, and Antigravity usage

From the repository root, run this host-side CLI utility with normal Bash permissions. It uses the existing local logins for all three services.

```bash
./scripts/coding-agents/usage.sh
```

Report all sections with the usage percentages and reset times as printed. The script attempts all three lookups and returns a nonzero exit status if any fails. Keep any successful sections and state which lookup failed using the command's error output.
