---
description: Install the verified Optimized-Claude tools, MCP servers, and plugins (idempotent; once per machine).
allowed-tools: Bash, Read
argument-hint: "[--minimal|--full]"
---
Run the one-time setup from this plugin's catalog. Be idempotent and honest about anything skipped.

1. Read `${CLAUDE_PLUGIN_ROOT}/SETUP.md` for the full catalog and exact commands.
2. Check what already exists — `claude mcp list`, `claude plugin list`, `gh auth status` — and skip those.
3. Install the core MCP servers (context7, sequential-thinking, memory) and add the marketplaces, then install the always-on plugins: `security-guidance`, `claude-md-management`, `session-report`, `commit-commands`, `code-review`. Skip any step whose prerequisite (Node, `gh`, an API key like `CONTEXT7_API_KEY`/`GITHUB_PAT`) is missing — tell me what's missing rather than faking it.
4. Verify (`claude mcp list` / `claude plugin list`), create the marker `~/.claude/.optimized-claude-setup`, then report **one** summary line plus the manual steps left for me (auth, API keys). Don't narrate each command.

Honor `$ARGUMENTS`: `--minimal` = MCP + always-on only (default); `--full` = also add the language LSPs and workflow packs matching this project's stack.
