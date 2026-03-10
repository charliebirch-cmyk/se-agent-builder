# SE Design Philosophy

> **The SE lens for evaluating every build decision.** This page maps Relevance AI engineering principles to SE-specific application, defines the three-layer architecture, and gives you scripts for pushing back on bad requests.

## Relevance Wiki Principles -> SE Application

| Wiki Principle | What It Means for SEs |
|---------------|----------------------|
| **No Tools Fail** | Every tool handles edge cases explicitly. Empty inputs, missing fields, API timeouts -- all produce a clear message, never a silent failure. SEs test failure paths *before* success paths. |
| **Built for Future** | Parameterize everything. If a client says "just hardcode it," push back -- the next client will need it different. Use variables, not literals. |
| **Quality Above Cost** | Use the best model for the job. Don't downgrade to save credits unless the budget requires it. A wrong answer is more expensive than a slow one. |
| **Agents are Employees** | Write system prompts like onboarding docs for a new hire. Include what to do, what NOT to do, escalation paths, and examples of good output. |
| **Modular Design** | One tool does one thing. One agent handles one domain. Compose via workforces. Never build a "god agent" that does everything. |
| **Cut Costs** | After the build works, optimize. Move deterministic logic from LLM to code steps. Cache repeated lookups. But never optimize *before* it works. |
| **Faster than Fast** | Parallel where possible. If two tools don't depend on each other, run them in parallel. Measure latency, report it to the client. |

## Three Layers of SE Architecture

Every SE build should be decomposable into three layers:

### Layer 1: Data Flow

Where data comes from, how it moves, where it lands.

- **Sources**: CRM webhooks, scheduled triggers, manual input, Avoma calls
- **Movement**: API calls, knowledge table reads/writes, tool chaining
- **Destinations**: CRM updates, Slack notifications, email, dashboards

> **Ask:** "Can I draw the data flow on a whiteboard in under 60 seconds?"
> If no -- the architecture is too complex. Simplify.

### Layer 2: Decision Logic

Where decisions are made and by whom (LLM vs code).

- **Code steps**: Deterministic branching, field mapping, data transformation
- **LLM steps**: Ambiguous classification, content generation, summarization
- **Business rules**: Centralized in one tool, not scattered across agents

> **Ask:** "If I change a business rule, how many files do I touch?"
> If more than one -- centralize.

### Layer 3: Action Execution

What actually happens in the external world.

- **Write operations**: CRM updates, email sends, Slack messages
- **Unit of action**: One entity per execution. Never batch writes in the same agent task.
- **Audit trail**: Every write operation traceable back to the trigger event.

> **Ask:** "If this action fails halfway, what state is the data in?"
> If unclear -- add checkpoints.

## When to Push Back

| Client Request | Why It's Problematic | What to Say Instead |
|---------------|---------------------|---------------------|
| "Just put it all in one agent" | Violates modular design, impossible to debug | "I'll build it as a workforce so we can see exactly where issues occur." |
| "Hardcode the company name" | Violates built for future, blocks reuse | "I'll parameterize it so this works for any client without code changes." |
| "Skip error handling, it's a demo" | Demos become pilots, pilots become production | "I'll add lightweight error handling now -- takes 5 min, saves hours later." |
| "Use GPT-3.5 to save money" | Wrong answers cost more than slow ones | "Let me build with the right model first, then optimize once accuracy is proven." |
| "Can the agent also do X?" | Scope creep into god-agent territory | "That's a separate concern -- I'll add a second agent to the workforce." |

---

> **Relationship to Core MCP:** The SE layer is an **overlay**, not a fork. Never modify `src/`, `CLAUDE.md`, or other skills in the core repo. Reference core skills for standard ops. If a pattern proves universal, propose it upstream via PR.
