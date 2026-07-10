---
description: Turn on hard enforcement (secret & destructive-command guards) and verify it blocks.
allowed-tools: Bash, Read
---
This plugin ships a `PreToolUse` guard (`hooks/hooks.json` → `hooks/guard.js`) that blocks staging/committing secrets and destructive git/filesystem commands (`rm -rf /`, `push --force`, `reset --hard`, branch/repo deletes) whenever the plugin is enabled **and** Node is installed.

1. Confirm Node is available (`node -v`); if not, tell me to install it — the guard is dormant without it.
2. Confirm the plugin is enabled (`claude plugin list`).
3. Offer the optional extras in `${CLAUDE_PLUGIN_ROOT}/HOOKS.md`: hookify markdown rules (protect `main`, milestone-commit nudge) and a project-scoped `settings.json` variant.
4. **Verify by observation:** attempt a guarded action on a throwaway (e.g. `git add .env`) and confirm it is blocked. Report exactly what is and isn't active.
