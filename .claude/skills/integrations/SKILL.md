---
name: integrations
description: Integration guides for external platforms commonly used in SE builds
---

## When to Use
- Building a new integration with an external platform
- Looking up API authentication, endpoints, or patterns for a known platform
- Creating a new integration guide from the template

## Available Integrations

| Platform | File | Auth Method | Common Use Cases |
|----------|------|-------------|-----------------|
| Avoma | [avoma.md](avoma.md) | API key | Post-call CRM updates, action item routing, call scoring |
| HubSpot | [hubspot.md](hubspot.md) | OAuth or API key | Contact management, deal pipeline, audit trail |

## Adding a New Integration

1. Copy [template.md](template.md) to a new file named after the platform (e.g., `salesforce.md`)
2. Fill in all bracketed placeholders
3. Include: overview, common integrations table, API auth, key endpoints, quick start, glossary
4. Open a PR

## SE-Specific Considerations

All integrations built by SEs must follow these patterns:

- **Unit of Action** — Process one record per trigger, not batches
- **Error Handling** — Handle rate limits, missing fields, API timeouts
- **Audit Trail** — Log every write operation with who/when/why
- **Secrets** — Store all credentials as Relevance secrets, never hardcode
- **Note Step** — Document field mappings and business rules in tool's first step

## Reference Files

| File | Content |
|------|---------|
| [avoma.md](avoma.md) | Avoma conversation intelligence integration |
| [hubspot.md](hubspot.md) | HubSpot CRM integration |
| [template.md](template.md) | Blank template for new integrations |
