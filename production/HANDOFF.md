# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Scene 1's picture is complete: all 22 shots have footage. 20 have owner-approved takes. 1.14
(sh140 t004) and 1.16 (sh160 t004) are kept as lip-sync bases (D-0020); they're approved after
lip-sync. The full cut is `production/exports/main/main-DRAFT-v4/main-DRAFT-v4.mp4` (71.1 s,
picture only), with the timeline in `production/edits/main.yaml`. Decisions D-0001 to D-0024.

## In flight

- No generation jobs. The review desk runs on this Mac (port 4790, opentunnel route; URL in
  `.studio-cache/review-desk/url`; restart with `scripts/review-desk`).

## Pending owner actions

- Add FAL_KEY to `.env` (agents can't read or edit `.env`; verify with `scripts/studio providers`).
  R-0038 and R-0039 (fal lip-sync model, fal allowed) are approved.
- Record the scene 1 lines on the desk's "Record dialogue lines" page (`production/audio/dialogue/lines.yaml`).
- Watch main-DRAFT-v4 and give pacing notes.

## Next actions, in order

1. Lip-sync pass (D-0017/D-0020) for 1.3, 1.4, 1.5a, 1.14, 1.16, 1.17 and 1.18 once FAL_KEY and the
   recordings exist: per shot, a spec bump adding inputs `source_video` (the approved or base take,
   trimmed per the edit) and `audio` (the owner's newest recording), model `sync-lipsync`, a cap of
   earlier spend plus about $0.14/s × the clip length; the owner approves; generate; review
   (anatomy + mouth); take requests. Then approve 1.14 and 1.16 as lip-synced takes.
2. Sound pass (editor): the owner's dialogue, drip, hum, slam, rattles, the 1.16 door shake in the
   edit, room tone. No music decision yet.
3. Plan scene 2 (D-0016 lessons, the anatomy check, caps that include earlier spend).

## Lessons and rules (keep)

- Seedance copies the end frame: the last keyframe must show exactly the end instant, with
  correct anatomy (AGENTS.md anatomy check).
- Kathy speaking in Seedance breaks her deadpan: generate her silent and lip-sync (D-0020). Slow
  blinks are fine (D-0022).
- Shot caps (`budget_usd`) count ALL spend across spec versions (D-0022).
- Prefer free edit fixes before retakes (D-0023), but check that the fix is actually feasible
  first (the 1.13 door patch wasn't).
- One animator submits jobs at a time (parallel submits collided on the lock); reviewers can run
  in parallel. codex-still allows 3 runs at once (each run takes only its own image).
- Plain language in request reasons on the desk: the owner denied a request they couldn't parse.
  A denial makes the take permanently rejected.

## Known tooling gaps

- `take.yaml` doesn't record `--param` values (for example generate_audio).
- File clips in timelines (conformed retimes, splices, holds) bypass the render's approval check,
  and `render.json` marks them `approved: true` anyway. Review the timeline by hand before locking.
- The timeline schema has no speed change or frame-hold, so those are conformed with scripts in
  `production/edits/conform/sc01/`.
- The cinematographer can't write `shots/*/prompts/`; the director moves prompts there.

## Budget

Approved $110; $34.95 charged, $75.05 remaining (see `scripts/studio cost`).

## Running unattended

- The review desk server and the opentunnel route (`scripts/review-desk stop` to stop).
