# Optimized-Claude

A reusable operating package that makes Claude Code smarter, token-efficient, better at tool/subagent selection, verification-driven, and consistent about maintaining a cohesive GitHub repo per project. Built from the two Claude Platform docs (Prompting Opus 4.8, Reducing latency) plus an 80-agent verification sweep of real 2026 plugins/skills/MCP.

## Quickstart

**Install in Claude Code** — add the marketplace, install the plugin:
```
/plugin marketplace add Zuil909/optimized-claude
/plugin install optimized-claude@optimized-claude
```
> Terminal one-liner: `claude plugin marketplace add Zuil909/optimized-claude && claude plugin install optimized-claude@optimized-claude`

That enables — in **every future chat** — the operating-doctrine skill, the utility commands below, and a secret / destructive-command guard hook.

**Commands**
| Command | Does |
|---|---|
| `/optimized-claude:activate` | Adopt the operating doctrine for this session |
| `/optimized-claude:setup` | Install the verified tools / MCP / plugins (once per machine) |
| `/optimized-claude:harden` | Turn on the secret & destructive-command guards, and verify they block |
| `/optimized-claude:new-repo` | Scaffold a cohesive GitHub repo for the current project |
| `/optimized-claude:audit-tokens` | Find and cut token waste |

**No plugin?** Paste `plugins/optimized-claude/CLAUDE.md` into your first message, or copy it to `~/.claude/CLAUDE.md` for always-on rules. `setup.ps1` (repo root) is a standalone Windows tool installer.

## On by default (no action needed)
Once installed, **every new chat** starts optimized automatically:
- A **`SessionStart` hook** injects the operating rules (concision, token discipline, right-tool & subagent selection, verify-don't-claim, repo hygiene) into the session — so Claude behaves optimally without you invoking anything.
- A **`PreToolUse` guard** blocks committing secrets and destructive commands (needs Node installed; dormant without it).
- **First run:** if the optional tools aren't set up yet, Claude is prompted to run `/optimized-claude:setup` (idempotent) to add the verified MCP servers and always-on plugins.

The `/commands` and the doctrine skill are available on top of this.

## Turn it off
- **Soft (keep it installed):** set env `OPTIMIZED_CLAUDE_DISABLE=1` — the session-start injection and guard are skipped.
- **Disable:** `/plugin disable optimized-claude@optimized-claude` (re-enable with `/plugin enable`).

## What's inside
```
.claude-plugin/marketplace.json      # marketplace manifest (the one-line add)
plugins/optimized-claude/
  .claude-plugin/plugin.json         # plugin manifest
  commands/                          # the /optimized-claude:* utilities
  skills/optimized-claude/SKILL.md   # operating-doctrine skill
  hooks/hooks.json + guard.js        # secret & destructive-command guard
  CLAUDE.md                          # full operating doctrine
  SETUP.md                           # verified tool / MCP / plugin catalog
  HOOKS.md                           # enforcement options (hookify + settings.json)
setup.ps1                            # optional standalone Windows installer
```

## Uninstall
`/plugin uninstall optimized-claude@optimized-claude`, then `/plugin marketplace remove optimized-claude`. Optional: delete `~/.claude/.optimized-claude-setup`; undo tools with `claude mcp remove <name>` / `claude plugin uninstall <slug>@<marketplace>`.

## Contributing
Issues and PRs welcome — especially new verified plugins/skills, corrected install slugs, and hook templates for other shells/OSes. Please keep entries **verified** (link the source) and note the date.

## Notes
- Verified **2026-07**. Plugin slugs drift — re-check via `claude plugin` (Discover) before installing.
- Unofficial community project; not affiliated with or endorsed by Anthropic. "Claude" and "Claude Code" are Anthropic's. Review any command before running it.
