# Production Readiness Checklist

> **Run this checklist before handing off any SE build.** Every item must pass or have a documented exception.

## Architecture Checks

- [ ] **Unit of action** -- Each agent task operates on exactly one entity
- [ ] **No find-and-do** -- Finder agents separate from doer agents
- [ ] **Centralized business rules** -- Thresholds and mappings in one tool
- [ ] **Parameterized** -- No duplicate tools/agents differing by one value
- [ ] **Code steps for deterministic logic** -- If/else in code, not LLM
- [ ] **Data routing** -- Agents pass structured data, not prose instructions
- [ ] **Compute at right level** -- Logic where the data naturally resides

## Documentation Checks

- [ ] **Note steps** -- All tools with 3+ steps have Note as first transformation
- [ ] **Action IDs documented** -- Agent action entries have clear names/descriptions
- [ ] **Workforce flow documented** -- Node/edge graph understandable from config
- [ ] **Client tracker updated** -- `.local/clients.local.md` reflects current state
- [ ] **System prompts reviewed** -- Read like onboarding docs (do, don't do, examples)

## Testing Checks

- [ ] **Tools tested individually** -- Each via `relevance_trigger_tool` with realistic input
- [ ] **Tools return data** -- No empty `{}` responses (output config issue)
- [ ] **Agents tested individually** -- Each via `relevance_trigger_agent_sync`
- [ ] **Workforce tested e2e** -- Full pipeline via `relevance_get_workforce_task_messages`
- [ ] **Edge cases tested** -- Empty inputs, missing fields produce clear errors
- [ ] **Eval suite exists** -- At least 3-5 test cases with expected outputs

## Operations Checks

- [ ] **Triggers configured** -- Webhooks, schedules, or manual triggers tested
- [ ] **Error handling exists** -- Failures produce actionable messages
- [ ] **Credit usage estimated** -- Monthly consumption forecasted
- [ ] **Rate limits considered** -- External API limits accounted for
- [ ] **Project access verified** -- Client has appropriate access
- [ ] **Secrets managed** -- All credentials as Relevance secrets, none hardcoded

## Handoff Checks

- [ ] **Admin access granted** -- Client can view/edit all agents, tools, workforces
- [ ] **Team briefing completed** -- Client walked through system architecture
- [ ] **Maintenance plan agreed** -- Who handles updates, who monitors
- [ ] **Escalation path documented** -- Client knows how to reach SE team
- [ ] **Knowledge transfer** -- Client team can explain what each agent does

## Sign-Off

| Role | Name | Date | Status |
|------|------|------|--------|
| SE Owner | | | Approved / With exceptions |
| Client Contact | | | Acknowledged |
| SE Manager | | | Reviewed (enterprise only) |

> **Exceptions:** If any check doesn't pass, document: which check, why it's not met, risk level (Low/Medium/High), and mitigation plan.
