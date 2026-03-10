# se-agent-builder

A Claude Code project for building and managing Relevance AI agents.

## Prerequisites

- [Claude Code](https://claude.ai/claude-code) CLI installed
- [relevance-mcp-core](https://github.com/your-org/relevance-mcp-core) cloned as a sibling directory and built (`npm install && npm run build`)
- Python 3
- Node.js

## Setup

Clone both repos side by side, then run the setup script:

```bash
git clone <this-repo-url> se-agent-builder
git clone <relevance-mcp-core-url> relevance-mcp-core
cd relevance-mcp-core && npm install && npm run build && cd ..
cd se-agent-builder && bash scripts/setup.sh
```

The script will:
1. Check that `node`, `python3`, and `relevance-mcp-core` are available
2. Prompt for your first Relevance AI project credentials and create `projects.json`
3. Configure the Claude Code statusline

Then start Claude Code:

```bash
claude
```

## Managing projects

All Relevance AI project credentials live in `projects.json`. You can:

- **Add projects** by editing `projects.json` directly (see `projects.json.example` for the format)
- **Switch projects** at runtime using the `relevance_switch_project` MCP tool — no restart needed
- **List projects** using the `relevance_list_projects` MCP tool

## Project structure

```
scripts/
  setup.sh              # One-time setup (projects + statusline)
  setup-statusline.sh   # Statusline-only setup
  statusline.sh         # Statusline script (shows active Relevance project + model)
.mcp.json               # MCP server config (committed, no credentials)
projects.json           # Relevance AI project credentials (gitignored)
projects.json.example   # Template for projects.json
```
