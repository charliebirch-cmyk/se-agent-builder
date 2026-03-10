# HubSpot Integration

> **HubSpot** is a CRM platform with contacts, companies, deals, and tickets. Integrates via REST API (OAuth or private app token). Supports webhooks for real-time triggers.

## Why It Matters for SEs

HubSpot is the **most common CRM** in Relevance AI client engagements. Most SE builds touch HubSpot at some point.

> **SE difference from Sales builds:** Production reliability means proper error handling for API rate limits, field validation before writes, and audit trails on every CRM update.

## Common Integrations

| Integration | Trigger | What It Does | Key API |
|------------|---------|-------------|---------|
| Contact Management | Webhook: contact created | Enrich, score, route to rep | Contacts API |
| Email Tracking | Schedule: check emails | Summarize threads, detect sentiment | Engagements API |
| Webhook Triggers | HubSpot workflow | Fire agent on CRM events | Webhooks API |
| Deal Pipeline | Webhook: stage change | Update forecast, notify team | Deals API |
| Custom Properties | Agent action | Write results back to CRM | Properties API |
| Notes & Activities | Agent action | Log agent actions for audit trail | Engagements API |

## Advanced Mode

### Authentication Options

| Method | Use Case | Setup |
|--------|----------|-------|
| **OAuth** (Recommended) | Production integrations | Connect in Relevance project settings |
| **Private App Token** | Dev/testing | Store as secret: `hubspot_api_key` |

**Base URL:** `https://api.hubapi.com`

### Python: Contact Management

```python
import requests

HUBSPOT_TOKEN = "your-token"
HEADERS = {
    "Authorization": f"Bearer {HUBSPOT_TOKEN}",
    "Content-Type": "application/json"
}

# Search contact by email
def get_contact(email: str):
    return requests.post(
        "https://api.hubapi.com/crm/v3/objects/contacts/search",
        headers=HEADERS,
        json={"filterGroups": [{"filters": [{
            "propertyName": "email",
            "operator": "EQ",
            "value": email
        }]}]}
    ).json()

# Update contact
def update_contact(contact_id: str, properties: dict):
    return requests.patch(
        f"https://api.hubapi.com/crm/v3/objects/contacts/{contact_id}",
        headers=HEADERS,
        json={"properties": properties}
    ).json()
```

### Python: Deal Pipeline

```python
def get_deals_by_stage(stage: str, limit: int = 100):
    return requests.post(
        "https://api.hubapi.com/crm/v3/objects/deals/search",
        headers=HEADERS,
        json={
            "filterGroups": [{"filters": [{
                "propertyName": "dealstage",
                "operator": "EQ",
                "value": stage
            }]}],
            "limit": limit,
            "properties": ["dealname", "amount", "closedate"]
        }
    ).json()

def update_deal_stage(deal_id: str, new_stage: str, reason: str = ""):
    properties = {"dealstage": new_stage}
    if reason:
        properties["stage_change_reason"] = reason
    return requests.patch(
        f"https://api.hubapi.com/crm/v3/objects/deals/{deal_id}",
        headers=HEADERS,
        json={"properties": properties}
    ).json()
```

### Python: Audit Trail (Notes)

```python
import time

def log_agent_action(contact_id, agent_name, action, details):
    note_body = f"**Agent: {agent_name}**\n\nAction: {action}\n\nDetails:\n{details}"
    return requests.post(
        "https://api.hubapi.com/crm/v3/objects/notes",
        headers=HEADERS,
        json={
            "properties": {
                "hs_note_body": note_body,
                "hs_timestamp": str(int(time.time() * 1000))
            },
            "associations": [{
                "to": {"id": contact_id},
                "types": [{"associationCategory": "HUBSPOT_DEFINED", "associationTypeId": 202}]
            }]
        }
    ).json()
```

## SE-Specific Considerations

### Rate Limits
- 100 req/10s (private apps)
- 150 req/10s (OAuth)
- Use unit of action pattern
- Add retry for 429 responses

### Field Validation
- Check required fields exist
- Validate email format
- Verify deal stage values
- Check property exists before write

### Audit Trail
- Create custom properties (once)
- Write HubSpot note per change
- Include: agent, action, reason, timestamp

## 5-Minute Quick Start

1. **Get token**: HubSpot -> Private Apps -> Create -> Copy access token
2. **Add as secret**: `hubspot_api_key`
3. **Search**: `relevance_search_transformations({ query: "hubspot" })` (20+ available!)
4. **Wrap**: `relevance_create_tool_from_transformation({ transformationId: "hubspot_search_contacts" })`
5. **Test**: `relevance_trigger_tool({ studioId: "...", params: { email: "test@example.com" } })`
6. **Attach to agent** and test end-to-end

## Glossary

| Term | Definition |
|------|-----------|
| Object | CRM entity type: Contact, Company, Deal, Ticket, or Custom Object |
| Property | A field on an object (e.g., `email`, `dealstage`, `amount`) |
| Association | Relationship between objects (e.g., Contact <-> Deal) |
| Pipeline | Sequence of stages (e.g., Prospect -> Qualified -> Closed Won) |
| Engagement | Activity record: email, call, meeting, note, task |
| Workflow | HubSpot automation -- can trigger webhooks for Relevance agents |
