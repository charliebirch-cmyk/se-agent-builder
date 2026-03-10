#!/bin/bash
# Statusline for Claude Code — shows active Relevance AI project + model
# Works for any user; resolves paths dynamically.

CS="$HOME/.claude/settings.json"
SF="/tmp/relevance-mcp-session-${PPID}"

# Read JSON input from stdin
INPUT=$(cat)

# Extract the project directory from the JSON input
PROJECT_DIR=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('workspace', {}).get('project_dir', ''))" 2>/dev/null)

# Locate projects.json in this repo
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
PJ="$REPO_DIR/projects.json"

# Only show the Relevance project name when inside this project folder
if [[ "$PROJECT_DIR" == "$REPO_DIR" || "$PROJECT_DIR" == "$REPO_DIR/" ]]; then
  # Prefer per-session file (written by MCP server), fall back to projects.json
  if [ -f "$SF" ]; then
    NAME=$(cat "$SF" 2>/dev/null)
  elif [ -f "$PJ" ]; then
    NAME=$(python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
key = d.get('activeProject', '')
name = d.get('projects', {}).get(key, {}).get('name', key)
print(name)
" "$PJ" 2>/dev/null)
  fi
else
  NAME=$(basename "$PROJECT_DIR")
fi

if [ -f "$CS" ]; then
  MODEL=$(python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
print(d.get('model', 'unknown'))
" "$CS" 2>/dev/null)
fi

if [ -n "$NAME" ]; then
  printf "\033[38;5;214m⚡ %s\033[0m " "$NAME"
fi
printf "\033[38;5;141m🤖 %s\033[0m" "${MODEL:-unknown}"
