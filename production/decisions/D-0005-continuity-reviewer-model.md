---
id: D-0005
title: The continuity supervisor runs on GPT Sol 6.2 at medium effort
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
Should the continuity supervisor run on a different model family from the authoring agents
(recommended decide later; options yes, different family, or no, same model)?

## Decision
"Yes, let's run on GPT Sol 6.2 on medium effort."

## Consequences
- `.opencode/opencode.jsonc` sets `agents.continuity-supervisor.model` to
  `openai/gpt-6.2-sol#medium` (OpenAI provider, the owner's subscription). The installed agent
  file is unchanged.
- `review.command` in the production.yaml proposal records how to run it from a shell:
  `opencode run --agent continuity-supervisor --model openai/gpt-6.2-sol#medium`.
