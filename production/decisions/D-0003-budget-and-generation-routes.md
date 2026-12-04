---
id: D-0003
title: $10 development budget; stills via the Codex CLI on the ChatGPT subscription; video via Seedance on OpenRouter after a mock rehearsal
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
1. First development budget for designs, keyframes and animatic stills (recommended $25).
2. Video route: mock first, then Grok via API (recommended), mock then a fal model, the Grok
   app by hand, or decide later.
3. Image route, once it was clear the OpenAI subscription is not reachable as a studio image
   provider: the owner makes stills in ChatGPT and agents import them (recommended), GPT Image
   via OpenRouter, or both.
4. Follow-up from the owner: can agents generate stills with the Codex CLI on the ChatGPT login,
   which needs an exception to the AGENTS.md rule against generating outside scripts/studio?

## Decision
1. "$10. But let's please leverage our OpenAI provider for images since that will just go towards
   my subscription."
2. "Mock first, and then let's use seedance via openrouter."
3. "You make them in ChatGPT; we import."
4. "Yes, add the exception." The owner installed the Codex CLI and logged in with ChatGPT.

## Consequences
- A $10 development budget request is filed at setup; `planned_usd` is proposed at 10 for now
  and grows by later requests (video budgets come shot by shot).
- **Stills exception (owner-approved):** agents may make still images (designs, keyframes,
  storyboard frames) only with `scripts/codex-still`, which runs the Codex CLI on the owner's
  ChatGPT login and refuses an API-key login. Never video, audio or any other provider. Every
  result lands in the git-ignored `production/inbox/` and enters the record only through
  `scripts/studio asset version --file` or `scripts/studio keyframe|reference --file`. Its
  prompt is kept next to the asset or in the shot's `prompts/`. These stills cost nothing in the
  ledger (flat-rate subscription). The owner may still make stills by hand in ChatGPT and drop
  them in `production/inbox/` for import.
- Video: rehearse the whole pipeline with the `mock` provider in dry-run mode. Then Seedance
  (`seedance-2.5`, `seedance-2.5-flash`) via OpenRouter, after the owner (a) sets
  `OPENROUTER_API_KEY` in the git-ignored `.env` and (b) approves a config proposal adding
  `openrouter` to `allowed_providers` and switching `generation.mode` to `live`.
- The Grok-specific prompt kit in the style guide needs adapting to Seedance (open question).
