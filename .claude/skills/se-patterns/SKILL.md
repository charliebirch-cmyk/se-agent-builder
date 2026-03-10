---
name: se-patterns
description: SE design philosophy, architecture patterns, and decision guides for production-grade Relevance AI builds
---

## When to Use
- Designing a new agent, tool, or workforce system
- Reviewing an existing build for production readiness
- Choosing which architecture pattern to apply
- Pushing back on client requests that violate SE principles
- Debugging production failures (start with Unit of Action)

## Quick Reference: 6 Patterns + Decision Sequence

Check patterns in this order. The first "no" tells you which pattern to apply:

1. **Unit of Action** — Is each task scoped to one entity? *Fix this first.*
2. **Note Step** — Does every 3+ step tool have documentation?
3. **Centralize Rules** — Are business rules in one place?
4. **Code Over LLM** — Are deterministic decisions in code steps?
5. **Parameterize** — Any duplicated tools or agents?
6. **Compute at Right Level** — Is logic in the right layer?
7. **Data Over Routing** — Do agents pass data, not instructions?
8. **Audit Enrichment** — Do writes include who/when/why?

## Pattern Summary

| Pattern | Problem It Solves | Key Question |
|---------|------------------|--------------|
| Compute at Right Level | Logic in wrong layer | "Where does this data naturally live?" |
| Parameterize | Tool/agent duplication | "Am I copy-pasting to change one value?" |
| Centralize Rules | Scattered business logic | "How many places define this rule?" |
| Code Over LLM | Wasted credits on deterministic logic | "Can this be if/else?" |
| Data Over Routing | Invisible control flow | "Am I passing data or instructions?" |
| Audit Enrichment | Untraceable agent actions | "Can I explain WHY from data alone?" |

## Reference Files

| File | Content |
|------|---------|
| [design-philosophy.md](design-philosophy.md) | SE lens for build decisions, 3-layer architecture, push-back scripts |
| [unit-of-action.md](unit-of-action.md) | The foundational pattern — one entity per task |
| [system-design-patterns.md](system-design-patterns.md) | All 6 architecture patterns with anti-patterns and examples |
| [note-step.md](note-step.md) | Documentation-as-first-step pattern for tools |
| [decision-guide.md](decision-guide.md) | Meta-guide: which pattern to apply when |
