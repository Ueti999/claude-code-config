#!/usr/bin/env bash
# bootstrap.sh — Set up Claude Code global config on a new machine.
# Usage: git clone <repo> ~/claude-code-config && cd ~/claude-code-config && ./bootstrap.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "=== Claude Code Config Bootstrap ==="
echo "Repo: $REPO_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

# 1. Backup existing files
for f in CLAUDE.md settings.json mcp_servers.json; do
  if [ -f "$CLAUDE_DIR/$f" ] && [ ! -L "$CLAUDE_DIR/$f" ]; then
    echo "[backup] $CLAUDE_DIR/$f → $CLAUDE_DIR/$f.bak"
    cp "$CLAUDE_DIR/$f" "$CLAUDE_DIR/$f.bak"
  fi
done

# 2. Symlink top-level config files
echo ""
echo "[symlink] Linking config files..."
ln -sf "$REPO_DIR/CLAUDE.md"      "$CLAUDE_DIR/CLAUDE.md"
ln -sf "$REPO_DIR/settings.json"  "$CLAUDE_DIR/settings.json"

# 3. Merge mcp_servers.json (repo portable entries + local entries)
MCP_REPO="$REPO_DIR/mcp/mcp_servers.json"
MCP_LOCAL="$CLAUDE_DIR/mcp_servers.json"
if [ -f "$MCP_LOCAL" ]; then
  echo "[merge] Merging mcp_servers.json (repo + existing local entries)..."
  MERGED=$(jq -s '.[0] * .[1]' "$MCP_REPO" "$MCP_LOCAL")
  echo "$MERGED" > "$MCP_LOCAL"
else
  cp "$MCP_REPO" "$MCP_LOCAL"
fi

# 4. Symlink hooks
echo "[symlink] Linking hooks..."
mkdir -p "$CLAUDE_DIR/hooks"
for hook in git-commit-reminder.sh tts.sh voice_input.sh; do
  ln -sf "$REPO_DIR/hooks/$hook" "$CLAUDE_DIR/hooks/$hook"
  chmod +x "$REPO_DIR/hooks/$hook"
done

# 5. Set up tts.env if missing
TTS_ENV="$CLAUDE_DIR/hooks/tts.env"
if [ ! -f "$TTS_ENV" ]; then
  echo ""
  echo "[setup] tts.env not found. Creating from example..."
  cp "$REPO_DIR/hooks/tts.env.example" "$TTS_ENV"
  chmod 600 "$TTS_ENV"
  echo "  → Edit $TTS_ENV and set OPENAI_API_KEY"
fi

# 6. Symlink agents
echo "[symlink] Linking agents..."
mkdir -p "$CLAUDE_DIR/agents"
for f in "$REPO_DIR/agents/"*.md; do
  ln -sf "$f" "$CLAUDE_DIR/agents/$(basename "$f")"
done

# 7. Symlink skills
echo "[symlink] Linking skills..."
mkdir -p "$CLAUDE_DIR/skills"
for d in "$REPO_DIR/skills/"*/; do
  skill=$(basename "$d")
  ln -sfn "$d" "$CLAUDE_DIR/skills/$skill"
done

# 8. Install draw.io MCP
echo ""
echo "[npm] Installing @drawio/mcp globally..."
if command -v npm &>/dev/null; then
  npm install -g @drawio/mcp
  echo "  ✓ drawio-mcp installed"
else
  echo "  ✗ npm not found — install Node.js >= 18 first, then run: npm install -g @drawio/mcp"
fi

# 9. settings.local.json reminder
if [ ! -f "$CLAUDE_DIR/settings.local.json" ]; then
  echo ""
  echo "[info] No settings.local.json found. Create one from the example for machine-specific overrides:"
  echo "  cp $REPO_DIR/settings.local.json.example $CLAUDE_DIR/settings.local.json"
fi

echo ""
echo "=== Bootstrap complete ==="
echo "Next: edit $TTS_ENV and add your OPENAI_API_KEY"
echo "      Restart Claude Code to pick up the new config"
