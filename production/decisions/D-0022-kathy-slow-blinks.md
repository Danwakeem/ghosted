---
id: D-0022
title: Kathy's slow blinks are on character; shot caps include all earlier spend
date: 2026-12-05
decided_by: owner
status: decided
---

## Question
The style guide lists "slow blinks" in Kathy's deadpan acting, but prompts and reviewers had been
told "eyes open, no blinking", so single unhurried blinks were failing takes (1.18 t006 at about
1.9 s). Are slow blinks fine (recommended), or must her eyes stay open?

## Decision
"Slow blinks are fine."

## Consequences
- One unhurried, deadpan blink is on model. Takes still fail on grimaces, smiles, bared teeth,
  squeezed or surprised eyes, and eyes shut for a long stretch (as in the earlier 1.5a rises).
  Prompts and reviews from now on use this rule; it amends the eyes wording in D-0020.
- Process note (the director's mistake, no owner decision needed): a shot's `budget_usd` cap counts
  ALL spend on that shot across spec versions. New spec requests set the cap to the earlier spend
  plus attempts × estimate.
