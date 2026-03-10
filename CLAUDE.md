# SE Agent Builder (Layer 2)

The SE (Solution Engineering) layer for production-grade Relevance AI builds. This is an **opinionated overlay** on top of the core MCP (`relevance-mcp-core`) — it never modifies core, only adds SE-specific patterns, checklists, integration guides, and client management workflows.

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

## Relationship to Core MCP (Layer 1)

This layer **never modifies** core MCP files. It provides:
- Opinionated guidance for SE-grade builds
- Patterns extracted from real client engagements
- Integration guides specific to SE workflows
- Client accountability tools

For core operations, use the standard MCP skills from `relevance-mcp-core`:
- `managing-relevance-agents/` — Creating and configuring agents
- `managing-relevance-tools/` — Building tools and transformations
- `managing-relevance-workforces/` — Multi-agent systems

## Session Start

1. **Check for updates**: `git fetch origin && git status -uno`
   - If updates available with no conflicts -> pull automatically
   - If conflicts -> inform the user and offer to resolve

2. **Check client tracker**: If `.local/clients.local.md` exists, note active clients for context.

## Multi-Project Setup

Copy `projects.json.example` to `projects.json` and fill in your credentials. Switch projects with:
```
relevance_switch_project({ projectKey: "acme-prod" })
```

See `.claude/skills/client-management/SKILL.md` for full workflow.

## SE vs Other Teams

| Dimension | Sales / Marketplace | Solution Engineers |
|-----------|--------------------|--------------------|
| Priority | Fast time to value, good demo | Reliability, separation of concerns |
| Build approach | Quick wins, templates | Production-grade, tested |
| Error handling | Best effort | Explicit, logged, recoverable |
| Architecture | Single agent, few tools | Workforce pipelines, parameterized |
| Documentation | Optional | Required (Note steps, client tracker) |
