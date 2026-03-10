#!/bin/bash
# One-time setup for se-agent-builder.
# Run after cloning:  bash setup.sh
set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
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

# --- Configure .mcp.json ---
MCP_JSON="$REPO_DIR/.mcp.json"

if [ -f "$MCP_JSON" ]; then
  echo "[ok] .mcp.json already exists — skipping"
else
  # Read credentials from projects.json
  ACTIVE_PROJECT="$(python3 -c "
import json
with open('$PROJECTS_JSON') as f:
    d = json.load(f)
ap = d['activeProject']
p = d['projects'][ap]
print(p['region'])
print(p['project'])
print(p['apiKey'])
")"

  MCP_REGION="$(echo "$ACTIVE_PROJECT" | sed -n '1p')"
  MCP_PROJECT="$(echo "$ACTIVE_PROJECT" | sed -n '2p')"
  MCP_API_KEY="$(echo "$ACTIVE_PROJECT" | sed -n '3p')"

  python3 -c "
import json, sys
d = {
    'mcpServers': {
        'relevance-ai': {
            'type': 'stdio',
            'command': 'node',
            'args': [sys.argv[1] + '/dist/index.js'],
            'env': {
                'US_RELEVANCE_REGION': sys.argv[2],
                'US_RELEVANCE_PROJECT': sys.argv[3],
                'US_RELEVANCE_API_KEY': sys.argv[4],
                'RELEVANCE_PROJECTS_FILE': sys.argv[5]
            }
        }
    }
}
with open(sys.argv[6], 'w') as f:
    json.dump(d, f, indent=2)
    f.write('\n')
" "$MCP_CORE" "$MCP_REGION" "$MCP_PROJECT" "$MCP_API_KEY" "$PROJECTS_JSON" "$MCP_JSON"

  echo "[ok] Created .mcp.json"
fi

# --- Configure statusline ---
STATUSLINE="$REPO_DIR/scripts/statusline.sh"
SETTINGS="$HOME/.claude/settings.json"
STATUSLINE_CMD="bash $STATUSLINE"

if [ -f "$STATUSLINE" ]; then
  chmod +x "$STATUSLINE"
else
  echo "WARNING: statusline.sh not found at $STATUSLINE — skipping statusline setup"
fi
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
