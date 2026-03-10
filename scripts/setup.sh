#!/bin/bash
# One-time setup for se-agent-builder.
# Run after cloning:  bash scripts/setup.sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
MCP_CORE="$(dirname "$REPO_DIR")/relevance-mcp-core"

echo "=== se-agent-builder setup ==="
echo ""

# --- Check prerequisites ---
missing=()
command -v node  >/dev/null 2>&1 || missing+=("node")
command -v python3 >/dev/null 2>&1 || missing+=("python3")

if [ ${#missing[@]} -gt 0 ]; then
  echo "ERROR: Missing required tools: ${missing[*]}"
  exit 1
fi

# --- Check for relevance-mcp-core sibling repo ---
if [ ! -d "$MCP_CORE" ]; then
  echo "ERROR: relevance-mcp-core not found at $MCP_CORE"
  echo "Clone it as a sibling directory first:"
  echo "  git clone <relevance-mcp-core-url> $MCP_CORE"
  exit 1
fi

if [ ! -f "$MCP_CORE/dist/index.js" ]; then
  echo "ERROR: relevance-mcp-core is not built."
  echo "Run:  cd $MCP_CORE && npm install && npm run build"
  exit 1
fi

echo "[ok] Prerequisites found"

# --- Configure projects.json ---
PROJECTS_JSON="$REPO_DIR/projects.json"

if [ -f "$PROJECTS_JSON" ]; then
  echo "[ok] projects.json already exists — skipping"
else
  echo ""
  echo "--- Add your first Relevance AI project ---"
  read -rp "Project key (e.g. my-project): " PROJECT_KEY
  read -rp "Display name (e.g. My Project): " PROJECT_NAME
  read -rp "Region code (e.g. f1db6c, bcbe5a): " REGION
  read -rp "Project ID: " PROJECT_ID
  read -rp "API key (sk-...): " API_KEY

  if [ -z "$PROJECT_KEY" ] || [ -z "$REGION" ] || [ -z "$PROJECT_ID" ] || [ -z "$API_KEY" ]; then
    echo "ERROR: All fields are required."
    exit 1
  fi

  python3 -c "
import json, sys
d = {
    'activeProject': sys.argv[1],
    'projects': {
        sys.argv[1]: {
            'name': sys.argv[2] or sys.argv[1],
            'region': sys.argv[3],
            'project': sys.argv[4],
            'apiKey': sys.argv[5]
        }
    }
}
with open(sys.argv[6], 'w') as f:
    json.dump(d, f, indent=2)
    f.write('\n')
" "$PROJECT_KEY" "$PROJECT_NAME" "$REGION" "$PROJECT_ID" "$API_KEY" "$PROJECTS_JSON"

  echo "[ok] Created projects.json"
fi

# --- Configure statusline ---
STATUSLINE="$SCRIPT_DIR/statusline.sh"
SETTINGS="$HOME/.claude/settings.json"
STATUSLINE_CMD="bash $STATUSLINE"

chmod +x "$STATUSLINE"
mkdir -p "$HOME/.claude"

if [ -f "$SETTINGS" ]; then
  python3 -c "
import json, sys
with open(sys.argv[1]) as f:
    d = json.load(f)
d['statusLine'] = {'type': 'command', 'command': sys.argv[2]}
with open(sys.argv[1], 'w') as f:
    json.dump(d, f, indent=2)
    f.write('\n')
" "$SETTINGS" "$STATUSLINE_CMD"
else
  python3 -c "
import json, sys
d = {'statusLine': {'type': 'command', 'command': sys.argv[2]}}
with open(sys.argv[1], 'w') as f:
    json.dump(d, f, indent=2)
    f.write('\n')
" "$SETTINGS" "$STATUSLINE_CMD"
fi

echo "[ok] Statusline configured"

echo ""
echo "Setup complete! Start Claude Code in this directory:"
echo "  cd $REPO_DIR && claude"
echo ""
echo "To add more projects, edit projects.json directly."
echo "To switch projects at runtime, use the relevance_switch_project tool."
