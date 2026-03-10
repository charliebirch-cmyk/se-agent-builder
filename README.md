# SE Agent Builder (Layer 2)

The SE (Solution Engineering) layer for production-grade Relevance AI builds. An opinionated overlay on top of [relevance-mcp-core](https://github.com/RelevanceAI/relevance-mcp-core) (Layer 1).

## What is Layer 2?

Layer 1 (`relevance-mcp-core`) provides the core MCP tools for building on Relevance AI — it's unopinionated and works for any team.

Layer 2 adds SE-specific:
- **Design patterns** — Unit of Action, 6 system design patterns, decision guides
- **Client management** — Track active projects, handoff readiness
- **Integration guides** — Avoma, HubSpot, and a template for adding more
- **Production checklists** — Architecture reviews, testing, handoff preparation

## Prerequisites

1. [Claude Code](https://claude.ai/code) installed
2. [relevance-mcp-core](https://github.com/RelevanceAI/relevance-mcp-core) set up as Layer 1

## Quick Setup

```bash
# 1. Clone this repo
git clone https://github.com/RelevanceAI/se-agent-builder.git

# 2. Copy project config
cp projects.json.example projects.json
# Edit projects.json with your credentials

# 3. Set up local client tracker
mkdir -p .local
cp .claude/skills/client-management/client-tracker.template.md .local/clients.local.md
```

## Adding as a Second Layer

This repo works alongside `relevance-mcp-core`. Claude Code reads both `CLAUDE.md` files — Layer 1 for core operations, Layer 2 for SE patterns and workflows.

Open Claude Code in this directory and it will automatically pick up the SE skills.

## Contributing

SE best practices evolve. When you discover a pattern in a Slack thread or client engagement:

1. Create a branch
2. Update the relevant skill file
3. Open a PR with context on why the pattern matters

## Skills Reference

| Skill | Files | Purpose |
|-------|-------|---------|
| `se-patterns/` | 6 files | Design philosophy, patterns, decision guide |
| `client-management/` | 2 files | Client tracker system |
| `integrations/` | 4 files | Platform integration guides |
| `production-readiness/` | 3 files | Build type spectrum, checklists |
