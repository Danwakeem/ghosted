---
id: D-0001
title: The film is "Ghosted", delivered at 16:9, 1280x720, 24 fps
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
Working title and output format. Recommended: Ghosted, 16:9, 1920x1080, 24 fps. Alternative:
16:9, 1280x720, 24 fps (cheaper per video second on most providers, upscale later if needed).

## Decision
"Ghosted, 16:9 720p 24fps."

## Consequences
- `production.yaml` format: aspect 16:9, resolution 1280x720, fps 24 (config proposal filed at
  setup; the owner approves it).
- Video takes are requested at 720p. Seedance prices in providers.yaml are for 720p.
- The 12 fps "on twos" stop-motion feel in the style guide is a look inside the 24 fps delivery.
- An upscale pass for a 1080p master can be decided later, at the edit.
