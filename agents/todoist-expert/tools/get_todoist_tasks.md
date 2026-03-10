# Get Todoist Tasks

## IDs
- Studio ID: `51e32b28-4069-4208-a827-fe8f0e3244b7`
- Action ID: `481acdbd15abc458`

## Purpose
Retrieve and filter tasks from Todoist using filter queries, project IDs, or label names.

## Architecture
JS resolve_request -> todoist_api_call -> JS format_result

The `call_todoist` step references the resolved path directly via `{{steps.resolve_request.output.transformed.path}}` rather than routing through state_mapping. This avoids creating a phantom `path` param that the UI flags as a missing input.

**state_mapping** only contains `params.*` entries (filter, project_id, label, oauth_account_id). Inter-step data flows directly via `{{steps.*}}` references.

## Parameters
| Param | Type | Required | Description |
|-------|------|----------|-------------|
| filter | str | No | Todoist filter query (e.g. "today", "overdue", "p1") |
| project_id | str | No | Filter by project ID |
| label | str | No | Filter by label name |
| oauth_account_id | str | Yes (fixed) | OAuth account (set once at config time) |

## Native Step
- Transformation: `todoist_api_call` (GET, path built by resolve_request)
- Key param mappings: filter, project_id, label passed as query params via JS step
