---
description: Find and cut token waste in this session/project.
allowed-tools: Bash, Read
---
Audit token usage and propose concrete cuts:

1. If the `session-report` plugin is installed, run it and summarize the biggest costs (largest prompts, cache misses, subagent spend). Otherwise assess the current context heuristically.
2. Recommend specific actions from the doctrine: `/compact` or `/clear` at task boundaries, isolating big reads inside subagents, routing high-volume work to Haiku (`fast-worker`), tightening `CLAUDE.md`, and enabling prompt caching.
3. Give a short prioritized list — biggest savings first. Be concise.
