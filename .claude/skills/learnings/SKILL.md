---
name: learnings
description: Extract learnings from the current conversation and update the top-level CLAUDE.md file, then create a PR for review.
argument-hint: "[optional: specific topic to focus on]"
---

# Generate Learnings from Conversation

Review the full conversation context and extract actionable learnings that should be persisted in the top-level CLAUDE.md file.

## Step 1: Extract Learnings

Analyze the conversation for:
- New patterns or conventions discovered
- Gotchas, bugs, or pitfalls encountered and resolved
- Platform behavior that was unclear and is now understood
- Workflow improvements or preferences expressed by the user
- Tool configuration patterns that worked (or didn't)
- Integration-specific knowledge gained

If $ARGUMENTS is provided, focus specifically on that topic area.

For each learning, determine:
1. Which section of CLAUDE.md it belongs in (Tools, Agent Config, Integrations, System Prompts, Local Context, etc.)
2. Whether it updates an existing bullet or adds a new one
3. The concise, actionable wording (imperative voice, include code snippets where relevant)

## Step 2: Present Learnings for Review

Before making any changes, present the extracted learnings to the user in this format:

```
## Proposed Learnings

### [Section Name]
- **New/Update**: [learning text]
- **New/Update**: [learning text]

### [Section Name]
- **New/Update**: [learning text]
```

Ask: "These are the learnings I extracted. Want me to add all of them, remove any, or adjust the wording?"

Wait for the user's confirmation before proceeding.

## Step 3: Update CLAUDE.md

After user approval:
1. Read the current CLAUDE.md at the top-level repo (the parent `.claude/CLAUDE.md`, NOT any project-level CLAUDE.md)
2. Insert each learning into the correct section
3. If updating an existing bullet, replace it cleanly
4. If adding new bullets, place them logically near related items in the section
5. Do NOT reorganize or reformat existing content - only add/update the approved learnings

## Step 4: Create PR

1. Create a new branch named `learnings/[short-descriptor]` (e.g. `learnings/oauth-selector-pattern`)
2. Commit only the CLAUDE.md changes with a clear commit message
3. Ask the user: "Ready to create the PR? I'll push to `learnings/[branch-name]` and open a PR."
4. Only after user confirms, push and create the PR with:
   - Title: "Learnings: [short description]"
   - Body summarizing what was added/changed and why
