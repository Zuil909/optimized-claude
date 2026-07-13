---
description: Turn on hard enforcement (secret & catastrophic-command guard) and verify it blocks.
allowed-tools: Bash, Read
---
This plugin ships a `PreToolUse` guard (`hooks/hooks.json` → `hooks/guard.js`) that blocks, per shell-segment: staging/committing a real `.env`, pasted secret key material, `git push --force` (not `--force-with-lease`), and catastrophic `rm -rf` of root/home/wildcard targets. It intentionally **allows** routine recoverable work (`git reset --hard`, `git clean`, `git branch -D`, `rm -rf ./x` or deep absolute paths) and mere mentions of these in `echo`/`grep`. It only runs when the plugin is enabled **and** Node is on the harness PATH.

1. Confirm Node is available (`node -v`). **If Node was just installed, it will NOT be on the running harness's PATH — you must FULLY restart Claude Code (quit and reopen, not just `/reload-plugins`) for hooks to see it.** Until then the guard silently no-ops; say so, don't imply protection.
2. Confirm the plugin is enabled (`claude plugin list`).
3. **Verify by observation:** in a throwaway git repo, attempt `git add .env` and confirm it is blocked; also confirm the negative control `git add .env.example` is allowed. Never claim the guard protects the user until you have seen it block.
4. Offer the optional extras in `${CLAUDE_PLUGIN_ROOT}/HOOKS.md` (protect-`main`, milestone-commit nudge). Report exactly what is and isn't active.
