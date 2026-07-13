# Optimized-Claude — Enforcement Hooks
<!-- A pasted prompt is *soft* guidance the model can drift from. Hooks are *hard*: the harness
     runs them, so they enforce rules deterministically. This is what makes "automatic" real.
     Templates below — review and test against your Claude Code version's hooks docs before trusting. -->

## Why
The doctrine asks Claude to never leak secrets, keep `main` releasable, and commit at milestones. Prompts can't *guarantee* that. Hooks can — the harness blocks or nudges regardless of model drift.

## The built-in guard (already shipped, v1.3)
Installing the plugin already wires `guard.js` as a `PreToolUse` hook. Per shell-segment it **blocks**: staging/committing a real `.env`, pasted secret key material, `git push --force` (allows `--force-with-lease`), and catastrophic `rm -rf` of root/home/wildcard targets. It **allows** routine recoverable work (`git reset --hard`, `git clean`, `git branch -D`, `rm -rf ./x` and deep absolute paths) and mere mentions inside `echo`/`grep`.
Two requirements: the plugin must be enabled, and **Node must be on the harness PATH**. If Node was just installed, the running session can't see it — **fully quit and reopen Claude Code** (not just `/reload-plugins`); until then the guard silently no-ops (the `SessionStart` hook prints a warning when this is the case). You only need Options A/B below if you want extra rules or to wire the guard somewhere else.

## Option A (recommended): hookify — rules in plain markdown, no code
Install `hookify@claude-plugins-official`, then add rules like these (it compiles them into real hooks; cross-platform):

- **Block committing secrets:** "Before any Bash command, if the command stages or commits a `.env` file or a string that looks like an API key/token/private key, block it and tell me to use `.env.example`."
- **Guard destructive commands:** "Before any Bash command containing `rm -rf`, `git push --force`, `git reset --hard`, or a branch/repo delete, stop and require my explicit confirmation."
- **Protect main:** "Before `git commit` or `git push` while on `main`/`master`, warn that main should stay releasable and suggest a feature branch."
- **Milestone reminder:** "When a work session ends with uncommitted changes, remind me to make a Conventional Commit."

## Option B (advanced): raw `settings.json` hooks
Put `guard.js` (in this folder) somewhere stable, then merge into `~/.claude/settings.json` (global) or `.claude/settings.json` (project). Exit code **2** on a `PreToolUse` hook blocks the tool call and feeds stderr back to Claude.

```jsonc
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "node \"$CLAUDE_PROJECT_DIR/.claude/guard.js\"" }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "git -C \"$CLAUDE_PROJECT_DIR\" status --porcelain | grep -q . && echo 'Uncommitted changes — consider /commit before ending.' || true" }
        ]
      }
    ]
  }
}
```
> Notes: `$CLAUDE_PROJECT_DIR` is set by Claude Code for hooks. On Windows the hook runs in the harness's shell; if `grep` isn't available, use the hookify path (Option A) instead, or swap the Stop command for a PowerShell equivalent. Confirm the hook event names/exit-code semantics against your installed version — they can change between releases.

## Verifying a hook actually fires
Trigger the guarded action on a throwaway file (e.g. try to `git add .env`) and confirm it's blocked. Never assume a hook works because it's configured — observe it block once.
