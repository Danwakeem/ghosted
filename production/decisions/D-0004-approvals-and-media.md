---
id: D-0004
title: Approvals may be confirmed with --yes; large media is not shared across machines yet
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
1. Approvals: terminal confirmation only (recommended, `allow_flag: false`) or also allow
   `--yes` (convenient inside an agent UI, but weaker: an agent that ignored its rules could
   pass `--yes` too).
2. Media sharing across machines: none for now (recommended), Git LFS, or an rclone object store.

## Decision
1. "I'm using OpenCode desktop, so I guess allow --yes." The director's tool permissions still
   deny it from running `scripts/studio approve` or `deny` in any form.
2. "None for now."

## Consequences
- `approvals.allow_flag: true` and `media.store: none` are in the production.yaml proposal.
  Until that proposal is approved, approvals need the terminal confirmation, including the
  approval of the proposal itself.
- Videos and audio stay git-ignored on this machine; record images (asset versions, keyframes)
  are committed. Git LFS and rclone are not installed; revisit before working on a second machine.
