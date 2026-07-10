# Optimized-Claude

A reusable operating package that makes Claude Code smarter, token-efficient, better at tool/subagent selection, verification-driven, and consistent about maintaining a cohesive GitHub repo per project. Built from the two Claude Platform docs (Prompting Opus 4.8, Reducing latency) plus an 80-agent verification sweep of real 2026 plugins/skills/MCP.

## Quickstart

**1. Install the skill (one line)** — copies the doctrine into `~/.claude/skills/` so it's available in every Claude Code chat.

macOS / Linux / Git Bash:
```bash
git clone --depth 1 https://github.com/Zuil909/optimized-claude /tmp/oc && mkdir -p ~/.claude/skills && cp -r /tmp/oc/skills/optimized-claude ~/.claude/skills/ && rm -rf /tmp/oc
```
Windows (PowerShell):
```powershell
git clone --depth 1 https://github.com/Zuil909/optimized-claude "$env:TEMP\oc"; New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\skills" | Out-Null; Copy-Item -Recurse -Force "$env:TEMP\oc\skills\optimized-claude" "$env:USERPROFILE\.claude\skills"; Remove-Item -Recurse -Force "$env:TEMP\oc"
```

**2. Use it** — in Claude Code, say *"follow the optimized-claude doctrine"* (it also auto-triggers at the start of engineering work).

**3. Install the tools (once, optional but recommended)** — set `CONTEXT7_API_KEY` / `GITHUB_PAT` env vars if you have them, then run `powershell -ExecutionPolicy Bypass -File .\setup.ps1` (Windows) or follow `SETUP.md`. A marker `~/.claude/.optimized-claude-setup` is written so future sessions skip setup.

> No install needed at all? Paste `CLAUDE.md` into your first message, or copy it to `~/.claude/CLAUDE.md` for always-on rules.

## What's inside
- **`CLAUDE.md`** — lean operating doctrine (the always-on rules)
- **`SETUP.md`** + **`setup.ps1`** — one-time verified tool/plugin/MCP install catalog + verification ladder
- **`hooks.md`** + **`guard.js`** — hard enforcement (secret & destructive-command guards)
- **`skills/optimized-claude/SKILL.md`** — the doctrine as an on-demand skill

## Enforcement (optional but recommended)
Turn the doctrine's promises into guarantees: install `hookify` and add the markdown rules in `hooks.md` (Option A), or wire `guard.js` via `settings.json` (Option B). Test that a guard actually blocks once before trusting it.

## Uninstall
Delete `~/.claude/skills/optimized-claude/`, remove any `hooks` block you added from `settings.json`, and (optionally) `~/.claude/.optimized-claude-setup`. MCP/plugins: `claude mcp remove <name>` / `claude plugin uninstall <slug>@<marketplace>`.

## Contributing
Issues and PRs welcome — especially new verified plugins/skills, corrected install slugs, and hook templates for other shells/OSes. Please keep entries **verified** (link the source) and note the date.

## Notes
- Verified **2026-07**. Plugin slugs drift — re-check via `claude plugin` (Discover) before installing.
- Unofficial community project; not affiliated with or endorsed by Anthropic. "Claude" and "Claude Code" are Anthropic's. Review any command before running it.
