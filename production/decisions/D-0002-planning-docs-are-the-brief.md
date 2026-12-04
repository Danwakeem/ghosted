---
id: D-0002
title: The owner's planning docs and reference stills are the starting brief, script, style guide and asset candidates
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
What to do with the existing `production planning/` docs (story, shot list, art direction) and the
38 reference stills in `assets/`: seed the production records and the asset catalog (recommended),
seed the docs only, or leave them as they are.

## Decision
"Seed records and catalog."

## Consequences
- `production/script.md` holds the story overview and the full shot list (scenes sc01 to sc06,
  about 4:12, PG, deadpan claymation comedy). `production/STYLE_GUIDE.md` holds the art
  direction. The originals in `production planning/` stay untouched as the owner's source.
- Every still is in `production/assets/catalog.yaml` as a candidate v1: 17 character assets
  (Kathy in 7 looks, Greg, Doug, the monster form, Reverend Miles, Dates 1 to 5, the match) and
  3 environments (apartment, bathroom, building exterior). None is canonical until the owner
  approves `scripts/studio request asset <id> 1`.
- The originals in `assets/` stay where they are; the catalog copies are the production record.
- Items still marked (guess) in the shot list and art direction are open questions in OPEN.md.
