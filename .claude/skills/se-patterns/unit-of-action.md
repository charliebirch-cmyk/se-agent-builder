# Unit of Action

> **The "unit of action" is the single atomic entity that one agent task operates on.** One lead. One deal. One ticket. Never "all leads" or "leads and deals together."

## Why It Matters for SEs

This is the **single most important pattern** for production reliability. When an agent task fails:

| | With Unit of Action | Without Unit of Action |
|-|--------------------|-----------------------|
| **Blast radius** | One record affected | Unknown -- did it process 3 of 50? |
| **Diagnosis** | You know exactly which record | Which 3? What state are the other 47? |
| **Recovery** | Retry that one record | Partial state, manual cleanup |

> SEs are accountable for production systems. Unit of action is how you sleep at night.

## The Pattern: One Entity Per Task

```
TRIGGER (webhook / schedule / manual)
  | passes ONE entity
AGENT (processes that entity)
  | writes result
DESTINATION (CRM update / notification / log)
```

## Anti-Patterns

### Anti-Pattern 1: Batch processing in a single task

```
Trigger: "Process all new leads from today"
Agent: Fetches 50 leads, loops, updates each
Problem: Fails at lead #23 -> leads 1-22 updated, 23-50 are not.
         No retry mechanism. Partial state.
```

### Anti-Pattern 2: Mixed entity types

```
Trigger: "New deal created"
Agent: Updates deal, ALSO updates contact, ALSO creates task
Problem: If contact update fails, deal is updated but task isn't.
         Three entities, three failure modes, one retry mechanism.
```

### Anti-Pattern 3: Find-and-do in one agent

```
Trigger: Schedule (daily)
Agent: Searches for stale deals, then updates each one
Problem: Search returns 100 deals. Context window fills up.
         Late deals get worse processing. Search + action logic coupled.
```

## Correct Patterns

### One entity, one task

```
Trigger: Webhook fires for EACH new lead (one at a time)
Agent: Receives one lead -> enriches -> updates CRM
Result: If it fails, exactly one lead is affected. Retry is trivial.
```

### Separate finder from doer

```
Finder Agent: Searches for stale deals -> outputs list
Workforce: Fans out, triggers Doer Agent once PER deal
Doer Agent: Receives one deal -> updates it
Result: Each deal is independent. Failures are isolated.
```

## Exception: Read-Only Aggregation

Aggregation across multiple entities is fine **if no writes happen**:
- **OK**: "Summarize all support tickets from this week" (read-only)
- **OK**: "Generate a report of deal pipeline" (read-only)
- **NOT OK**: "Summarize tickets and then close the resolved ones" (read + write)

## System Design Flow

| Event Source | Trigger | Agent |
|-------------|---------|-------|
| CRM webhook | Per-record trigger | Process one record |
| Schedule | Finder agent -> Workforce fan-out | Doer agent (xN) |
| Manual input | Direct trigger | Process one input |
| Avoma call end | Webhook | Process one call |

> **Key insight:** Triggers are where you enforce unit of action. If your trigger passes a batch, everything downstream is contaminated.

## SE Checklist

- [ ] **Single entity** -- Each agent task operates on exactly one entity
- [ ] **Identified entity type** -- You can name the unit (e.g., "one HubSpot contact")
- [ ] **Isolated failure** -- If this task fails, no other entity is affected
- [ ] **Retryable** -- Can re-trigger for a single entity without side effects

## Client Conversation Script

> **Client**: "Can we process all our leads at once?"
>
> **SE**: "Absolutely -- we'll set it up so each lead is processed individually in parallel. This means if one lead has bad data, it doesn't block the other 99. You get individual success/failure tracking, and you can retry any single lead without re-running the whole batch. It's actually faster too, because they run in parallel."

The sell: unit of action is **better for the client**, not just easier for us. Faster, more reliable, more observable.
