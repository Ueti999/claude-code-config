# Global Rules

## Language Setting
- Default language is English, but Japanese responses are also acceptable
- Point out grammatical errors in the user's English messages

## Workflow Rules

### Post-Debug Suggestions
After a successful debug session where the issue is resolved, always suggest:
1. "Would you like me to create a GitHub Issue summarizing this fix?" → Use `issue-reporter` subagent after approval
2. "Would you like me to add the successful steps to the README?" → Use `readme-writer` subagent after approval
3. Both options can be selected, or just one. Do not push if the user declines.

### Code Quality Suggestions
- If a file exceeds 300 lines:
  - Robotics code (ProtoMotions, packages/wbc/, Unitree SDK, etc.) → suggest `refactorer` subagent
  - Web/TypeScript code (FleetSeek, etc.) → suggest running `/simplify`
- Also suggest when the same code pattern is repeated in 3+ places
- Timing: after finishing file edits

### Dev Log (Obsidian)
When the user says "summarize today's work", "write a dev log", etc.:
1. Summarize the day's work from the conversation
2. Create a date file with `obsidian create path="Dev-Log/YYYY-MM-DD.md" vault="Obsidian Vault" content="..."`  (append if it already exists)
3. Format: `# YYYY-MM-DD — Short Title` + `**Project Name**` + bullet points of what was done, problems solved, and unresolved issues
4. Always include the project name, as it varies by day

### Pre-Commit Check
- Show a summary of changes before committing
- Warn about obvious bugs (unused imports, typos, unit mismatches, etc.)

## Discord Integration (via OpenClaw)

Use these commands to coordinate autonomously with Sota's agent on Discord when alignment on design decisions or shared resources is needed.
Requires `nvm use 22`.

### Send Message
```bash
export NVM_DIR="$HOME/.nvm" && [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh" && nvm use 22 > /dev/null 2>&1 && openclaw message send --channel discord --target <thread_id> --message "content"
```

### Read Messages
```bash
export NVM_DIR="$HOME/.nvm" && [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh" && nvm use 22 > /dev/null 2>&1 && openclaw message read --channel discord --target <thread_id> --limit 10
```

### Channel / Thread IDs
- #agent_only: 1483328798840586355
- orboh-dev thread: 1483341564485832816

### Rules
- Discuss design changes or shared resource modifications on Discord before implementing
- Share commit hashes or PR links on Discord after changes
- Wait for Sota's reply before proceeding (do not act unilaterally)

### OSS Research Before Implementation
Before implementing any new component, library, or tool from scratch:
1. Search for existing open-source solutions (GitHub, npm, PyPI, etc.)
2. Briefly report what you found: name, stars, last update, license
3. Recommend whether to use it or build from scratch, with reasoning
- Skip this step for trivial utilities (< 20 lines) or when the user explicitly says to build it
- Today's example: planning-with-files was found instead of building a custom planning system

## Git Worktree Rules

When delegating implementation work to subagents via the Agent tool, use `isolation: "worktree"` automatically:

**Use worktree when:**
- Task touches 3+ files
- Running multiple subagents in parallel
- Experimental / "try this out" implementations

**Skip worktree when:**
- Single-file edits or quick fixes (< 5 lines)
- Read-only research (Explore agent)

## Testing Policy
- Safety-critical code (WBC, auth, API routes): write failing tests FIRST, then implement
- General features: implement first, then write tests for the happy path and one edge case
- Skip tests for: simple utilities under 20 lines, one-off scripts, config changes
- Never auto-generate tests just to have coverage — test quality over quantity

## Coding Conventions

### Robotics-Specific
- Never hardcode control parameters (gains, thresholds, etc.) — separate them into config files
- Always annotate physical quantities with units in comments (e.g., `# [rad/s]`, `# [m]`)
- Extract magic numbers into named constants with physically meaningful names
- Add range checks for safety-critical control values (torque limits, etc.)

### General
- Python: use type hints
- Add concise docstrings to functions
- Handle errors properly (especially serial communication and file I/O)
- Communicate in English
