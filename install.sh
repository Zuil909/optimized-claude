#!/bin/sh
# Optimized-Claude installer for Claude Code (macOS / Linux / WSL / Git Bash).
# Usage: curl -fsSL https://raw.githubusercontent.com/Zuil909/optimized-claude/main/install.sh | sh
set -e

REPO="https://github.com/Zuil909/optimized-claude"
CLAUDE_DIR="${HOME}/.claude"
SKILLS_DIR="${CLAUDE_DIR}/skills"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Installing Optimized-Claude..."
mkdir -p "$SKILLS_DIR"

# 1) Fetch the repo (git if available, else tarball).
if command -v git >/dev/null 2>&1; then
  git clone --depth 1 "$REPO" "$TMP/oc" >/dev/null 2>&1
  SRC="$TMP/oc"
elif command -v curl >/dev/null 2>&1; then
  curl -fsSL "$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$TMP"
  SRC="$TMP/optimized-claude-main"
else
  echo "Need git or curl to install." >&2; exit 1
fi

# 2) Install the skill (works on every Claude Code surface, including the desktop app).
rm -rf "$SKILLS_DIR/optimized-claude"
cp -r "$SRC/plugins/optimized-claude/skills/optimized-claude" "$SKILLS_DIR/optimized-claude"
cp "$SRC/plugins/optimized-claude/CLAUDE.md" "$SKILLS_DIR/optimized-claude/CLAUDE.md" 2>/dev/null || true
echo "  skill      -> $SKILLS_DIR/optimized-claude"

# 3) If the Claude Code CLI is present, add the full plugin (auto-doctrine hook + /commands).
if command -v claude >/dev/null 2>&1; then
  claude plugin marketplace add Zuil909/optimized-claude >/dev/null 2>&1 || true
  claude plugin install optimized-claude@optimized-claude >/dev/null 2>&1 || true
  echo "  plugin     -> installed via claude CLI"
fi

# 4) Default-on for surfaces without plugin hooks: ensure the doctrine is in ~/.claude/CLAUDE.md (idempotent).
GLOBAL="$CLAUDE_DIR/CLAUDE.md"
MARK_START="<!-- >>> optimized-claude >>> -->"
if ! grep -qF "$MARK_START" "$GLOBAL" 2>/dev/null; then
  {
    printf '\n%s\n' "$MARK_START"
    cat "$SRC/plugins/optimized-claude/ACTIVE.md"
    printf '%s\n' "<!-- <<< optimized-claude <<< -->"
  } >> "$GLOBAL"
  echo "  doctrine   -> added to $GLOBAL"
else
  echo "  doctrine   -> already in $GLOBAL (skipped)"
fi

echo ""
echo "Done. Open a NEW Claude Code chat — optimizations apply automatically."
echo "Terminal also gets /optimized-claude:* commands. Disable anytime: export OPTIMIZED_CLAUDE_DISABLE=1"
