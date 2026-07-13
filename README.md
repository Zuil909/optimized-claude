# Optimized-Claude

A reusable operating package that makes Claude Code smarter, token-efficient, better at tool/subagent selection, verification-driven, and consistent about maintaining a cohesive GitHub repo per project. Built from the two Claude Platform docs (Prompting Opus 4.8, Reducing latency) plus an 80-agent verification sweep of real 2026 plugins/skills/MCP.

**[Benchmarks →](BENCHMARKS.md)** &nbsp;·&nbsp; ~29% fewer tokens at identical correctness across a 24-task, independently-graded A/B evaluation.

## Install — pick your platform

Claude runs on several surfaces with **different extension systems**, so there's no single universal installer. Each path below is one step.

**Claude Code (terminal, desktop app, or IDE) — one line:**

macOS / Linux / WSL / Git Bash:
```bash
curl -fsSL https://raw.githubusercontent.com/Zuil909/optimized-claude/main/install.sh | sh
```
Windows (PowerShell):
```powershell
irm https://raw.githubusercontent.com/Zuil909/optimized-claude/main/install.ps1 | iex
```
This installs the doctrine skill on every Claude Code surface and — if the `claude` CLI is present — the full plugin (auto `SessionStart` doctrine hook + `/commands` + secret/destructive-command guard). New chats are optimized automatically. *(Read any script before piping it.)*

Prefer the native plugin flow (terminal only)? `/plugin marketplace add Zuil909/optimized-claude` then `/plugin install optimized-claude@optimized-claude`.

**claude.ai (web / desktop / mobile)** — Claude Code plugins don't run here. Either:
- **Project:** create a Project and paste [`ACTIVE.md`](plugins/optimized-claude/ACTIVE.md) into its custom instructions, or
- **Skill (paid plans):** Settings → Capabilities → Skills → upload the `plugins/optimized-claude/skills/optimized-claude` folder (zipped).

**API / Agent SDK** — prepend [`ACTIVE.md`](plugins/optimized-claude/ACTIVE.md) (or the full [`CLAUDE.md`](plugins/optimized-claude/CLAUDE.md)) to your system prompt.

### Commands (Claude Code)
| Command | Does |
|---|---|
| `/optimized-claude:activate` | Adopt the operating doctrine for this session |
| `/optimized-claude:setup` | Install the verified tools / MCP / plugins (once per machine) |
| `/optimized-claude:harden` | Turn on the secret & destructive-command guards, and verify they block |
| `/optimized-claude:new-repo` | Scaffold a cohesive GitHub repo for the current project |
| `/optimized-claude:audit-tokens` | Find and cut token waste |

## On by default (no action needed)
Once installed, **every new chat** starts optimized automatically:
- A **`SessionStart` hook** injects the operating rules (concision, token discipline, right-tool & subagent selection, verify-don't-claim, repo hygiene) into the session — so Claude behaves optimally without you invoking anything, and Claude opens its first reply with a **`⚡ Optimized-Claude active`** indicator so you can see it's on.
- A **`PreToolUse` guard** blocks staging a real `.env`, pasted key material, `git push --force`, and catastrophic `rm -rf` (root/home/wildcard) — while allowing routine `git reset --hard`/`clean` and mere mentions. **Requires Node on PATH; after installing Node, fully restart Claude Code** — the session prints a warning while the guard is inert.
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
  hooks/hooks.json + guard.js        # SessionStart doctrine + secret/destructive guard
  ACTIVE.md                          # short doctrine injected each session (paste-kit for claude.ai/API)
  CLAUDE.md                          # full operating doctrine
  SETUP.md                           # verified tool / MCP / plugin catalog
  HOOKS.md                           # enforcement options (hookify + settings.json)
install.sh / install.ps1             # one-line cross-platform Claude Code installers
setup.ps1                            # optional standalone Windows tool installer
```

## Uninstall
`/plugin uninstall optimized-claude@optimized-claude`, then `/plugin marketplace remove optimized-claude`. Optional: delete `~/.claude/.optimized-claude-setup`; undo tools with `claude mcp remove <name>` / `claude plugin uninstall <slug>@<marketplace>`.

## Contributing
Issues and PRs welcome — especially new verified plugins/skills, corrected install slugs, and hook templates for other shells/OSes. Please keep entries **verified** (link the source) and note the date.

## Notes
- Verified **2026-07**. Plugin slugs drift — re-check via `claude plugin` (Discover) before installing.
- Unofficial community project; not affiliated with or endorsed by Anthropic. "Claude" and "Claude Code" are Anthropic's. Review any command before running it.
