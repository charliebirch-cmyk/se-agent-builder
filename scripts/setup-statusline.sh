#!/bin/bash
# Sets up the Claude Code statusline for this project.
# Run once after cloning:  bash scripts/setup-statusline.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATUSLINE="$SCRIPT_DIR/statusline.sh"
SETTINGS="$HOME/.claude/settings.json"

chmod +x "$STATUSLINE"

# Ensure ~/.claude directory exists
mkdir -p "$HOME/.claude"

STATUSLINE_CMD="bash $STATUSLINE"

if [ ! -f "$SETTINGS" ]; then
  # Create settings.json with just the statusline
  python3 -c "
import json
d = {'statusLine': {'type': 'command', 'command': '$STATUSLINE_CMD'}}
with open('$SETTINGS', 'w') as f:
    json.dump(d, f, indent=2)
    f.write('\n')
"
  echo "Created $SETTINGS with statusline configured."
else
  # Update existing settings.json, preserving other fields
  python3 -c "
import json
with open('$SETTINGS') as f:
    d = json.load(f)
d['statusLine'] = {'type': 'command', 'command': '$STATUSLINE_CMD'}
with open('$SETTINGS', 'w') as f:
    json.dump(d, f, indent=2)
    f.write('\n')
"
  echo "Updated $SETTINGS with statusline."
fi

echo "Done! Restart Claude Code to see the statusline."
