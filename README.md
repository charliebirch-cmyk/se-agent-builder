# SE Agent Builder

A Claude Code workspace for building and managing Relevance AI agents — with opinionated SE (Solution Engineering) patterns on top of [relevance-mcp-core](https://github.com/RelevanceAI/relevance-mcp-core).

## Prerequisites

- [Claude Code](https://claude.ai/claude-code) CLI installed
- [relevance-mcp-core](https://github.com/RelevanceAI/relevance-mcp-core) cloned as a sibling directory and built (`npm install && npm run build`)
- Python 3
- Node.js

## Setup

Clone both repos side by side, then run the setup script:

```bash
git clone https://github.com/RelevanceAI/se-agent-builder.git
git clone https://github.com/RelevanceAI/relevance-mcp-core.git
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

## SE Skills

| Skill | Files | Purpose |
|-------|-------|---------|
| `se-patterns/` | 6 files | Design philosophy, Unit of Action, system design patterns, decision guide |
| `client-management/` | 2 files | Client tracker system |
| `integrations/` | 4 files | Platform integration guides (Avoma, HubSpot) |
| `production-readiness/` | 3 files | Build type spectrum, checklists |

## Project structure

```
scripts/
  setup.sh              # One-time setup (projects + statusline)
  setup-statusline.sh   # Statusline-only setup
  statusline.sh         # Statusline script (shows active Relevance project + model)
  ask-all-knower.mjs    # Query the All Knower Agent workforce
  sync-obsidian.mjs     # Sync with Obsidian
.claude/skills/         # SE-specific skill files
.mcp.json               # MCP server config (committed, no credentials)
projects.json           # Relevance AI project credentials (gitignored)
projects.json.example   # Template for projects.json
```

## Contributing

SE best practices evolve. When you discover a pattern in a Slack thread or client engagement:

1. Create a branch
2. Update the relevant skill file
3. Open a PR with context on why the pattern matters
