---
id: D-0009
title: Video is generated silent; dialogue, effects and music are built in the edit
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
Seedance can generate sound with the video. Generate silent video and build sound in the edit
(recommended), let Seedance make audio, or decide later?

## Decision
"Silent video, sound in the edit."

## Consequences
- Shot generation passes `--param generate_audio=false` (or the model's fixed setting once the
  registry is updated); the AUDIO lines in the style guide's prompt kit become the editor's
  sound notes, not prompt text.
- The editor owns dialogue (voices to be chosen later), effects and music; the voice approach is
  a future decision.
