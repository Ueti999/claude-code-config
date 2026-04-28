# claude-code-config

Kota's portable Claude Code global configuration. Clone this on any machine and run `bootstrap.sh` to get a fully configured Claude Code environment instantly.

## What's included

| File/Dir | Purpose |
|---|---|
| `CLAUDE.md` | Global rules (language, workflow, Discord, testing, conventions) |
| `settings.json` | Core settings (hooks, plugins, effort level, permissions) |
| `mcp/mcp_servers.json` | Portable MCP servers (draw.io) |
| `hooks/tts.sh` | Stop hook — reads Claude's last message aloud (OpenAI TTS) |
| `hooks/git-commit-reminder.sh` | PostToolUse hook — prompts issue/README after commits |
| `hooks/voice_input.sh` | Toggle voice input via Whisper (Super+V) |
| `agents/` | Custom subagents (issue-reporter, readme-writer, refactorer) |
| `skills/` | Custom skills (planning-with-files) |

## Setup on a new machine

```bash
git clone https://github.com/Ueti999/claude-code-config.git ~/claude-code-config
cd ~/claude-code-config
chmod +x bootstrap.sh
./bootstrap.sh
```

Then edit `~/.claude/hooks/tts.env`:
```
OPENAI_API_KEY=sk-...
```

## What bootstrap.sh does

1. Backs up any existing `~/.claude/` files
2. Symlinks `CLAUDE.md` and `settings.json` into `~/.claude/`
3. Merges portable `mcp_servers.json` with any existing local entries
4. Symlinks all hooks, agents, and skills
5. Installs `@drawio/mcp` via npm globally
6. Creates `tts.env` from example (prompts you to fill in key)

## Machine-specific overrides

Put local project MCPs and secrets in `~/.claude/settings.local.json` (gitignored):

```json
{
  "mcpServers": {
    "my-local-server": {
      "command": "node",
      "args": ["/path/to/local/mcp/index.js"]
    }
  }
}
```

## draw.io MCP

Use `open_drawio_mermaid` for architecture diagrams — it opens draw.io in the browser with Mermaid syntax. Default to this for system diagrams.

Example prompt: *"Draw the WBC pipeline as an architecture diagram using draw.io"*

## Updating

Pull new changes and re-run bootstrap (safe to re-run):
```bash
cd ~/claude-code-config && git pull && ./bootstrap.sh
```

## What stays local (never committed)

- `hooks/tts.env` — OpenAI API key
- `settings.local.json` — machine-specific MCP servers and overrides
