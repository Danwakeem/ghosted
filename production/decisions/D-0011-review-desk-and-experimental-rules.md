---
id: D-0011
title: The owner reviews and approves on a phone-friendly review desk; process rules are experimental
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
How should the owner review and approve from a phone: a review desk served from the Mac
(recommended, with a password), letting the director approve on the owner's word, or terminal
only? The owner also said: "These rules that we've come up with are experimental, so I'm giving
express permission for us to change them when we find something we don't like."

## Decision
"Let's serve a page from my Mac via opentunnel with the approve/deny/feedback buttons, but no need
to password protect because this isn't that serious and I'll be quick to review." And: one
permanent site with a list of everything to review, each item opening to its description,
images or videos, and approve, deny and feedback buttons; not a new site per approval.

## Consequences
- `scripts/review-desk` runs `scripts/review-desk.mjs` on 127.0.0.1:4790 and publishes it with
  `opentunnel route add 4790`, whose random 16-character route name keeps the URL unguessable.
  No login. The URL is kept in the git-ignored `.studio-cache/review-desk/url`, not in git.
- The list shows pending requests (budget, config, spec, take, asset, timeline) and candidate
  designs. Approve and Deny run `scripts/studio approve|deny R-NNNN --yes --note ...`, so
  records, ledger and checks are the same as the terminal. "Make canonical" on a candidate files
  the asset request and approves it. Feedback is saved to `production/feedback/` for the director.
- Agents still never approve or deny, and never press the desk's buttons; filing requests and
  pointing the owner to the desk is how work waits for a decision.
- Process rules (AGENTS.md, the studio workflow, the desk) are experimental: when the owner and
  the director find one that doesn't work, the director proposes the change, the owner agrees,
  and it is recorded as a decision. Owner approvals themselves stay the owner's actions.
