# SE vs Sales Builds

> **Not all builds are equal.** This guide defines the spectrum from demo to enterprise and helps SEs determine the right level of investment.

## Build Type Spectrum

| Dimension | Demo | Pilot | Production | Enterprise |
|-----------|------|-------|------------|------------|
| Purpose | Show art of the possible | Prove value with real data | Run reliably day-to-day | Scale across teams |
| Duration | 30-min live build | 1-2 weeks | 1-3 months | Ongoing |
| Error handling | None | Basic | Comprehensive | Resilient |
| Testing | Manual walkthrough | Rubric + 3-5 cases | Eval suite + edge cases | Automated CI |
| Documentation | None | README | Note steps + tracker | Full runbook |
| Unit of action | Not required | Recommended | Required | Required + monitored |
| Patterns applied | 0-1 | 2-3 | All 6 | All 6 + custom |
| Maintained by | Nobody | SE | SE -> handoff | Client team + SE |

## What Makes a Build "Production-Grade"

- [ ] **Unit of action enforced** -- each task operates on one entity
- [ ] **Error handling exists** -- failures produce clear messages
- [ ] **Audit trail** -- every write traceable (who, when, why)
- [ ] **Note steps** -- all tools with 3+ steps documented
- [ ] **Centralized rules** -- thresholds/mappings in one place
- [ ] **Tested** -- eval suite with passing test cases
- [ ] **Client tracker updated** -- architecture, contacts, issues documented
- [ ] **Secrets managed** -- no hardcoded credentials
- [ ] **Parameterized** -- no duplicate tools differing by one value

## When to Convert Demo to Production

> **When you see these signals, stop iterating on the demo. Start a fresh production build.** Demos have tech debt that's faster to rebuild than refactor.

| Signal | What It Means |
|--------|--------------|
| Client says "can we use this with real data?" | Past demo, entering pilot |
| Client shares API credentials | Expects persistence and reliability |
| Client introduces ops/engineering team | Evaluating for production adoption |
| Demo shown to client's leadership | Expectations set; failure has consequences |
| Client asks about pricing/credits | Planning for ongoing use |

## Cost Estimation Template

```
Build: [Client] - [System Name]
Type: Demo / Pilot / Production / Enterprise

Components:
- Agents: [count] x [credits/run] x [runs/day]
- Tools: [count] x [credits/run] x [runs/day]
- Workforces: [count] x [agents] x [runs/day]
- Knowledge: [count] x [rows] x [queries/day]

Daily: [total credits]
Monthly: [x 30]

Optimization:
- [ ] Move [logic] from LLM to code (saves ~X%)
- [ ] Cache [data] to reduce lookups (saves ~X%)
- [ ] Downgrade [task] model (saves ~X%)
```
