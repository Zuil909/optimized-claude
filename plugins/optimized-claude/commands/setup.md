---
description: Install the verified Optimized-Claude tools, MCP servers, and plugins (idempotent; once per machine).
allowed-tools: Bash, Read
argument-hint: "[--minimal|--full]"
---
Run the one-time setup from this plugin's catalog. Be idempotent and honest about anything skipped.

1. Read `${CLAUDE_PLUGIN_ROOT}/SETUP.md` for the full catalog and exact commands.
2. **Check prerequisites first.** `node -v`, `git --version`, `gh auth status`. **Node is a hard dependency** for the npx-based MCP servers *and* the secret/command guard — if it is missing, offer to install it now (`winget install -e --id OpenJS.NodeJS.LTS` on Windows; `brew install node` / your package manager elsewhere) rather than silently skipping half the setup. **Warn that after installing Node the user must FULLY restart Claude Code** for hooks and new PATH to take effect.
3. Check what already exists (`claude mcp list`, `claude plugin list`) and skip those. Then install the core MCP servers (context7, sequential-thinking, memory), add the marketplaces, and install the always-on plugins: `security-guidance`, `claude-md-management`, `session-report`, `commit-commands`, `code-review`. Skip only steps whose prerequisite is genuinely unavailable (e.g. an API key like `CONTEXT7_API_KEY`/`GITHUB_PAT`) — name what's missing, never fake it or invent keys.
4. Verify (`claude mcp list` / `claude plugin list`), create the marker `~/.claude/.optimized-claude-setup`, then report **one** summary line plus the manual steps left for me. Don't narrate each command.

Honor `$ARGUMENTS`: `--minimal` = MCP + always-on only (default); `--full` = also add the language LSPs and workflow packs matching this project's stack.
