#!/bin/bash
# Global git commit reminder — after any `git commit`, nudge Claude to
# consider filing a GitHub Issue and updating the README if relevant.
# Non-blocking: exit 2 only feeds the reminder back as stderr so Claude
# sees it; the commit has already happened.
#
# Claude Code v2.x PostToolUse hook: input on stdin as JSON.

set -uo pipefail

input=$(cat)
command=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null || true)

if [[ -n "$command" ]] && printf '%s' "$command" | grep -q 'git commit'; then
    echo "📋 コミット検出: Issue作成やREADME更新が必要であれば提案してください (issue-reporter / readme-writer)" >&2
    exit 2
fi

exit 0
