#!/usr/bin/env node
/*
 * Optimized-Claude PreToolUse guard for Bash commands.
 * Reads the hook's JSON payload from stdin; exits 2 (block) on risky commands,
 * 0 (allow) otherwise. Stderr is shown to Claude as the block reason.
 * Wire it up via hooks.md Option B. Review/tune the patterns for your workflow.
 */
'use strict';

let raw = '';
process.stdin.on('data', c => (raw += c));
process.stdin.on('end', () => {
  let cmd = '';
  try {
    const p = JSON.parse(raw || '{}');
    cmd = (p.tool_input && (p.tool_input.command || p.tool_input.script)) || p.command || '';
  } catch (_) { /* if we can't parse, don't block */ }
  if (typeof cmd !== 'string' || !cmd) process.exit(0);

  const c = cmd.toLowerCase();

  // 1) Secrets being staged/committed
  const touchesEnv = /\b(git\s+add|git\s+commit)\b/.test(c) && /(^|[\s"'])\.env(\b|$)/.test(c) && !/\.env\.example/.test(c);
  // Obvious high-entropy key material pasted into a command
  const keyLike = /(sk-[a-z0-9]{20,}|ghp_[a-z0-9]{20,}|-----begin [a-z ]*private key-----|aws_secret_access_key)/i.test(cmd);

  // 2) Destructive / irreversible
  const destructive = [
    /\brm\s+-rf?\s+[\/~]/,            // rm -rf / or ~
    /\bgit\s+push\b.*--force(?!-with-lease)/,
    /\bgit\s+reset\s+--hard\b/,
    /\bgit\s+clean\s+-[a-z]*f/,
    /\bgit\s+branch\s+-D\b/,
    /\bgit\s+push\b.*\s--delete\b/,
  ].some(re => re.test(c));

  const reasons = [];
  if (touchesEnv) reasons.push('Refusing to stage/commit a .env file — use .env.example and keep secrets out of git.');
  if (keyLike)    reasons.push('Command appears to contain secret key material — remove it; never place secrets in commands.');
  if (destructive) reasons.push('Destructive/irreversible git/filesystem command — get explicit user confirmation first.');

  if (reasons.length) {
    process.stderr.write('[optimized-claude guard] Blocked:\n- ' + reasons.join('\n- ') + '\n');
    process.exit(2);
  }
  process.exit(0);
});
