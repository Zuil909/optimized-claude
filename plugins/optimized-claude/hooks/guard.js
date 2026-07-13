#!/usr/bin/env node
/*
 * Optimized-Claude PreToolUse guard for Bash commands.
 * Reads the hook JSON from stdin; exits 2 (block) on a genuinely dangerous
 * command, 0 (allow) otherwise. Stderr is shown to Claude as the block reason.
 *
 * Design goals (v1.3):
 *  - Match COMMANDS, not mentions: analyse each shell segment and only act when
 *    the segment *starts with* the dangerous invocation (so `echo "... rm -rf / ..."`
 *    or `grep "reset --hard"` are NOT blocked).
 *  - Block only high-blast-radius / irreversible actions and secrets. Routine,
 *    reflog-recoverable git (reset --hard, clean, branch -D) is allowed.
 */
'use strict';

let raw = '';
process.stdin.on('data', c => (raw += c));
process.stdin.on('end', () => {
  let cmd = '';
  try {
    const p = JSON.parse(raw || '{}');
    cmd = (p.tool_input && (p.tool_input.command || p.tool_input.script)) || p.command || '';
  } catch (_) { /* unparseable -> don't block */ }
  if (typeof cmd !== 'string' || !cmd) process.exit(0);

  const reasons = [];

  // 1) Secret key material pasted anywhere in the command (position-independent).
  if (/(sk-[a-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|-----begin [a-z ]*private key-----|aws_secret_access_key\s*=)/i.test(cmd)) {
    reasons.push('Command appears to contain secret key material — remove it; never place secrets in commands.');
  }

  // Split into shell segments so we judge invocations, not substrings inside echo/grep/comments.
  const segments = cmd.split(/\n|;|&&|\|\||[|&]/).map(s => s.trim()).filter(Boolean);

  for (const s of segments) {
    const l = s.toLowerCase();

    // 2) Staging/committing a real .env (allow .env.example / .sample / .template / .dist).
    if (/^git\s+(add|commit)\b/.test(l) &&
        /(^|[\s"'=/])\.env\b/.test(s) &&
        !/\.env\.(example|sample|template|dist|local\.example)/.test(s)) {
      reasons.push('Refusing to stage/commit a .env file — use .env.example and keep secrets out of git.');
    }

    // 3) Catastrophic recursive delete: rm -rf whose target is root / home / a bare wildcard.
    //    Deep or relative paths (rm -rf /tmp/x, rm -rf ./build) are allowed.
    if (/^(sudo\s+)?rm\s/.test(l) &&
        /(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r|-r\s+-f|-f\s+-r)/.test(l) &&
        /(^|\s)(\/|\/\*|~|~\/|\$home|\$\{home\}|\*|\.|\.\/)(\s|$)/.test(l)) {
      reasons.push('Catastrophic recursive delete (root / home / wildcard target) — target a specific path or confirm explicitly.');
    }

    // 4) Force-push rewrites shared history. Allow the safer --force-with-lease.
    if (/^git\s+push\b/.test(l) &&
        /(--force\b|(^|\s)-f\b)/.test(l) &&
        !/--force-with-lease/.test(l)) {
      reasons.push('git push --force rewrites shared history — use --force-with-lease or confirm explicitly.');
    }
  }

  if (reasons.length) {
    process.stderr.write('[optimized-claude guard] Blocked:\n- ' + [...new Set(reasons)].join('\n- ') + '\n');
    process.exit(2);
  }
  process.exit(0);
});
