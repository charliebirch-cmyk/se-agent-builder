---
name: production-readiness
description: Build type assessment and production readiness checklists for SE handoffs
---

## When to Use
- Determining the right level of investment for a build (demo vs pilot vs production)
- Preparing a build for client handoff
- Running a production readiness review
- Deciding whether to convert a demo into a production build

## Build Type Spectrum

| Dimension | Demo | Pilot | Production | Enterprise |
|-----------|------|-------|------------|------------|
| Purpose | Show art of the possible | Prove value with real data | Run reliably day-to-day | Scale across teams |
| Duration | 30-min live build | 1-2 weeks | 1-3 months | Ongoing |
| Error handling | None | Basic | Comprehensive | Resilient |
| Testing | Manual walkthrough | Rubric + 3-5 cases | Eval suite + edge cases | Automated CI |
| Unit of action | Not required | Recommended | Required | Required + monitored |
| Patterns applied | 0-1 | 2-3 | All 6 | All 6 + custom |

## Quick Checklist (Production)

- [ ] Unit of action enforced
- [ ] Error handling exists
- [ ] Audit trail on all writes
- [ ] Note steps on all 3+ step tools
- [ ] Centralized business rules
- [ ] Eval suite with 3-5 test cases
- [ ] Client tracker updated
- [ ] Secrets managed (no hardcoded creds)

See [checklist.md](checklist.md) for the full production readiness checklist.

## Reference Files

| File | Content |
|------|---------|
| [se-vs-sales.md](se-vs-sales.md) | Build type spectrum, production-grade criteria, conversion signals |
| [checklist.md](checklist.md) | Full production readiness checklist with sign-off |
