# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working in this repository.

## Project Overview

This is a Claude Code workspace for building and managing Relevance AI agents, tools, workforces, and knowledge bases. It connects to the Relevance AI platform via MCP tools provided by `relevance-mcp-core` (a sibling directory).

It also includes **SE (Solution Engineering) patterns** — opinionated design guidance for production-grade builds.

## Core Principles

| Principle | Rule |
|-----------|------|
| **Unit of Action** | Every agent task operates on exactly *one* entity. One lead. One deal. One ticket. Never batch. |
| **Separate Finding from Doing** | Never let the same agent search for records AND act on them. Finder != Doer. |
| **Document Everything** | All non-trivial tools start with a Note step. All clients tracked. All decisions audited. |

## Skills

| Skill | What it covers | When to use |
|-------|---------------|-------------|
| `se-patterns/` | Design philosophy, Unit of Action, 6 system design patterns, Note Step, decision guide | Designing or reviewing any SE build |
| `client-management/` | Client tracker system, project switching | Managing client projects and handoffs |
| `integrations/` | Avoma, HubSpot, integration template | Building integrations with external platforms |
| `production-readiness/` | SE vs Sales builds, production checklist | Preparing a build for handoff |

**Always read the relevant skill before starting work.** The skills contain detailed patterns, code examples, and anti-patterns.

## Project Structure

```
scripts/
  setup.sh              # One-time setup (projects + statusline)
  setup-statusline.sh   # Statusline-only setup
  statusline.sh         # Statusline script (shows active Relevance project + model)
  ask-all-knower.mjs    # Query the All Knower Agent workforce for platform knowledge
  sync-obsidian.mjs     # Sync with Obsidian
.claude/skills/         # SE-specific skill files
.mcp.json               # MCP server config (committed, no credentials)
projects.json           # Relevance AI project credentials (gitignored)
projects.json.example   # Template for projects.json
```

## Ask the All Knower Agent

When you need information about the Relevance AI platform, codebase, or features, query the **All Knower Agent** workforce:

```bash
node scripts/ask-all-knower.mjs "your question here"
```

Use this when MCP tools and local docs don't have the answer you need — especially for questions about platform internals, integration differences, or feature behavior.

## API Documentation

**If the MCP tools are not sufficient for your needs, refer to the full Relevance AI API documentation:**

https://api-f1db6c.stack.tryrelevance.com/latest/documentation

---

## Critical: Never Delete Relevance Assets Without Permission

**NEVER automatically delete any asset or content on Relevance AI.** Always ask the user for explicit permission before performing ANY delete operation.

## Session Start

1. **Check for updates**: `git fetch origin && git status -uno`
   - If updates available with no conflicts -> pull automatically
   - If conflicts -> inform the user and offer to resolve

2. **Check client tracker**: If `.local/clients.local.md` exists, note active clients for context.

## Relationship to Core MCP

For core operations, use the standard MCP skills from `relevance-mcp-core`:
- `managing-relevance-agents/` — Creating and configuring agents
- `managing-relevance-tools/` — Building tools and transformations
- `managing-relevance-workforces/` — Multi-agent systems

## Critical API Patterns

### Publish Behavior

| Operation | Auto-publishes? | Notes |
|-----------|-----------------|-------|
| `relevance_upsert_tool` | Yes | `relevance_publish_tool` returns friendly "already published" if called after |
| `relevance_save_agent_draft` | Yes (default) | Pass `autoPublish: false` to save draft only |
| `relevance_create_workforce` | Configurable | Use `shouldPublish: true` (default) |

### No Partial Updates for Agents

Tools auto-merge on update. **Agents do NOT** — always fetch first, merge, then save:

```
const {agent} = await relevance_get_agent({ agentId: "x" });
agent.name = "new";
await relevance_save_agent_draft({ agentId: "x", agentConfig: agent });
```

### `state_mapping` is REQUIRED for Tools

Every tool MUST have a `state_mapping` field. Without it, `{{search_query}}` won't resolve. Do NOT use curly braces in state_mapping values — use `"params.name"` not `"{{params.name}}"`.

### Agent Actions Require project/region

Every action must include `project` and `region` fields. The `region` must match **where the tool exists**, not your API region.

### Workforces, Not Sub-Agents

Adding sub-agents to an agent's `actions` array is **DEPRECATED**. Use workforces instead.

### Phantom Tools: Never Persist in Actions

Phantom tools are system-injected at runtime from agent settings. Never add them to `actions` manually. Enable via settings (e.g., `thinking_tool: { enabled: true }`). The MCP's `saveDraft` strips them automatically.

### Attaching Tools to Agents

Use `relevance_attach_tools_to_agent` — it handles fetch, merge, save, publish, action ID retrieval, and system prompt injection in one call. Test each tool with `relevance_trigger_tool` first — tools that return empty `{}` need their output config fixed.

### Reserved Variable Prefixes

| Prefix | Purpose |
|--------|---------|
| `secrets.*` | Project-level encrypted secrets |
| `snippets.*` | Project content templates |
| `_knowledge.*` | Knowledge set content |
| `_workforce_node.*` | Workforce system |
| `_mcp.*` | MCP integration |
| `_actions.*` | Agent action references |

### Template Resolution Priority

Resolution order: `secrets.*` → `snippets.*` → `_knowledge.*` → reserved prefixes → state object (`params.*`, `steps.*`, `node_context.*`)

## Multi-Project Setup

All Relevance AI credentials live in `projects.json`. Switch projects at runtime:

```
relevance_switch_project({ projectKey: "personal" })
```

No restart required. Use `relevance_list_projects` to see available projects.

## SE vs Other Teams

| Dimension | Sales / Marketplace | Solution Engineers |
|-----------|--------------------|--------------------|
| Priority | Fast time to value, good demo | Reliability, separation of concerns |
| Build approach | Quick wins, templates | Production-grade, tested |
| Error handling | Best effort | Explicit, logged, recoverable |
| Architecture | Single agent, few tools | Workforce pipelines, parameterized |
| Documentation | Optional | Required (Note steps, client tracker) |

## Handling Large MCP Tool Outputs

Tools like `relevance_get_task_view` and `relevance_trigger_agent_sync` can return 100KB-500KB+ JSON responses.

```bash
# CORRECT - limit input size FIRST
timeout 3s head -c 50000 /path/to/file.json | jq ...

# CORRECT - use timeout prefix
timeout 5s jq '.results[0]' /path/to/file.json
```

Don't grep large JSON files. Use `head -c` before piping. Set timeouts on bash commands.

## Proactive Testing

When creating a new **agent, tool, or workforce**, proactively create a testing rubric BEFORE building:

1. **Design Phase** - Create a testing rubric with 3-5 qualitative checks
2. **Present to User** - Ask: "Before I build this, here's my testing plan. Does this cover what you need?"
3. **Get Approval** - Wait for user confirmation or adjustments
4. **Build** - Create the agent/tool/workforce
5. **Execute Tests** - Run through the testing rubric
6. **Report Results** - Show pass/fail for each check
