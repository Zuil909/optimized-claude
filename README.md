# Optimized-Claude

A reusable operating package that makes Claude Code smarter, token-efficient, better at tool/subagent selection, verification-driven, and consistent about maintaining a cohesive GitHub repo per project. Built from the two Claude Platform docs (Prompting Opus 4.8, Reducing latency) plus an 80-agent verification sweep of real 2026 plugins/skills/MCP.

## Files
| File | Purpose | Loaded |
|---|---|---|
| `CLAUDE.md` | Lean operating doctrine (the always-on rules) | Every session |
| `SETUP.md` | One-time tool/plugin/MCP install catalog + verification ladder | Once |
| `setup.ps1` | Idempotent Windows installer for the setup commands | On demand |
| `hooks.md` + `guard.js` | Hard enforcement (secret/destructive-command guards, milestone nudge) | Via hooks |
| `skills/optimized-claude/SKILL.md` | The doctrine packaged as an on-demand skill | When triggered |

## Three ways to use it (pick one)
1. **As a skill (recommended — works in all future chats, cheap on tokens):** copy `skills/optimized-claude/` into `~/.claude/skills/`. Then say "follow the optimized-claude doctrine" (or let it auto-trigger). *This copy is already installed if you ran the setup step below.*
2. **As global rules:** copy `CLAUDE.md` to `~/.claude/CLAUDE.md` (loads every session — leanest-cost always-on option) or into a project root.
3. **As a paste:** paste `CLAUDE.md` into the first message of a chat.

## First-time setup
Run the tool/plugin install **once** (globally) + once per project for stack-specific bits:
- Fast: set `CONTEXT7_API_KEY` / `GITHUB_PAT` env vars (optional), then `powershell -ExecutionPolicy Bypass -File .\setup.ps1`.
- Manual/controlled: follow `SETUP.md` step by step.
- On success a marker `~/.claude/.optimized-claude-setup` is written so future sessions skip setup.

## Enforcement (optional but recommended)
Turn the doctrine's promises into guarantees: install `hookify` and add the markdown rules in `hooks.md` (Option A), or wire `guard.js` via `settings.json` (Option B). Test that a guard actually blocks once before trusting it.

## Uninstall
Delete `~/.claude/skills/optimized-claude/`, remove any `hooks` block you added from `settings.json`, and (optionally) `~/.claude/.optimized-claude-setup`. MCP/plugins: `claude mcp remove <name>` / `claude plugin uninstall <slug>@<marketplace>`.

## Contributing
Issues and PRs welcome — especially new verified plugins/skills, corrected install slugs, and hook templates for other shells/OSes. Please keep entries **verified** (link the source) and note the date.

## Notes
- Verified **2026-07**. Plugin slugs drift — re-check via `claude plugin` (Discover) before installing.
- Unofficial community project; not affiliated with or endorsed by Anthropic. "Claude" and "Claude Code" are Anthropic's. Review any command before running it.
