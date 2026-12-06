---
id: D-0027
title: Clips and the owner's voice may be uploaded to fal storage for lip-sync, deleted after 1 hour
date: 2026-12-06
decided_by: owner
status: decided
---

## Question
fal's lip-sync model refuses files embedded in the request and needs links, so inputs must be uploaded to
fal's storage, where anyone with the exact link can open them. Allow it with files that delete themselves
after 1 hour (recommended), after 1 day, or not at all (no lip-sync)?

## Decision
"Yes, delete after 1 hour."

## Consequences
- The studio tooling needs an upload step first (`production/proposals/fal-upload-brief.md`, for the
  ai-marketplace session). Agents can't edit `scripts/studio*`. No lip-sync job runs until it's installed.
- The expiry must really be set. If it can't be, don't upload; ask the owner.
- sc01-sh140 t006, the first try, failed before any processing. The ledger holds its $0.385 estimate as
  an unknown cost until the owner checks fal's billing page. One attempt is left on R-0104.

## Addendum (2026-12-06)
The fix exists: ai-marketplace commit 958ae85 (animation studio 0.1.1), on an unmerged branch. fal doesn't
confirm a file's expiry. The director offered a live test that uploads a few bytes and watches them being
deleted. The owner: "let's trust it. Yeah let's install."
- The owner then chose to merge it into `main` first. Install it from ai-marketplace `main` after the merge,
  once the D-0025 takes have finished, not during them. Check that `main` contains the reviewed change.
- The 1-hour expiry is requested on every upload, but it has not been observed to work.
