#!/bin/bash
# Statusline for Claude Code — shows active Relevance AI project + model
# Uses per-terminal session state (PPID-keyed) for project isolation.
# Falls back to projects.json if no session file exists.

# Read JSON input from stdin
INPUT=$(cat)

# Extract the project directory from the JSON input
PROJECT_DIR=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('workspace', {}).get('project_dir', ''))" 2>/dev/null)

# Look for projects.json in the workspace directory
PJ="$PROJECT_DIR/projects.json"

if [ -f "$PJ" ]; then
  # Determine active project key: session file first, then projects.json
  SESSION_FILE="/tmp/relevance-sessions/session-${PPID}.json"
  if [ -f "$SESSION_FILE" ]; then
    ACTIVE_KEY=$(python3 -c "import json; print(json.load(open('$SESSION_FILE')).get('activeProject',''))" 2>/dev/null)
  fi
  if [ -z "$ACTIVE_KEY" ]; then
    ACTIVE_KEY=$(python3 -c "import json; print(json.load(open('$PJ')).get('activeProject',''))" 2>/dev/null)
  fi

  # Look up the display name from projects.json
  NAME=$(python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
key = sys.argv[2]
name = d.get('projects', {}).get(key, {}).get('name', key)
print(name)
" "$PJ" "$ACTIVE_KEY" 2>/dev/null)
else
  # No projects.json — just show the directory name
  NAME=$(basename "$PROJECT_DIR")
fi

MODEL=$(echo "$INPUT" | python3 -c "
import json,sys
d=json.load(sys.stdin)
m=d.get('model', 'unknown')
print(m.get('display_name', m.get('id', 'unknown')) if isinstance(m, dict) else m)
" 2>/dev/null)

if [ -n "$NAME" ]; then
  printf "\033[38;5;214m⚡ %s\033[0m " "$NAME"
fi
printf "\033[38;5;141m🤖 %s\033[0m" "${MODEL:-unknown}"
