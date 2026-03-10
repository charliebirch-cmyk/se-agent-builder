---
name: client-management
description: Lightweight client tracking system for SE projects, integrated with multi-project config
---

## When to Use
- Adding a new client project
- Checking status of active clients
- Switching between client projects
- Preparing for a handoff
- Running production readiness checks for a client

## How It Works

| Component | Location | Shared? | Purpose |
|-----------|----------|---------|---------|
| Template | `client-tracker.template.md` | Yes (in repo) | Shared structure, versioned by team |
| Your tracker | `.local/clients.local.md` | No (gitignored) | Personal client data, never shared |

Claude Code can read and update your local copy during sessions.

## Setup (30 seconds)

```bash
mkdir -p .local
cp .claude/skills/client-management/client-tracker.template.md .local/clients.local.md
```

## Integration with projects.json

The `projectKey` in the tracker should match a key in `projects.json`:

```json
{
  "activeProject": "internal",
  "projects": {
    "acme-prod": {
      "name": "Acme Corp Production",
      "region": "bcbe5a",
      "project": "...",
      "apiKey": "sk-..."
    }
  }
}
```

Say "switch to Acme" and Claude Code handles the rest.

## Example Conversations

- "Add Acme Corp to my client tracker. Project key is `acme-prod`, I'm the SE owner, we're in the pilot phase. They have 2 agents and 5 tools."
- "What's the status of my active clients?"
- "Run the production readiness checklist for Acme Corp"
- "Switch to the Acme project and show me their agents"

## Reference Files

| File | Content |
|------|---------|
| [client-tracker.template.md](client-tracker.template.md) | Template to copy into `.local/clients.local.md` |
