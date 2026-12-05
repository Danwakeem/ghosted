# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Scene 1, the second batch: shots 1.3 to 1.10 (sc01-sh030, 040, 050, 055, 060, 070, 080, 090 and
100), with dialogue in 1.3, 1.4 and 1.5a (D-0017). 1.1 and 1.2 are done: approved takes sh010
t004 and sh020 t002, cut at the owner's "tightest" points (D-0016), in `production/edits/main.yaml`.
The owner approved the scene 1 animatic's pacing, but wants to judge it again with motion and dialogue.

## In flight

- The cinematographer is making keyframes for the batch-2 shots (at most 24 codex-still runs, no
  cost). It reports a contact sheet at `production/inbox/sc01-batch2-frames.jpg`. Check its report
  or `git status` for uncommitted keyframes before doing anything else.
- The review desk server runs on this Mac (127.0.0.1:4790), published through opentunnel. The URL
  is in `.studio-cache/review-desk/url`. If it's down, restart it with `scripts/review-desk`. Pages:
  pending requests, candidate designs, Takes, and "Record dialogue lines" (`/lines`, which reads
  `production/audio/dialogue/lines.yaml`).

## Pending owner decisions

- R-0038 (providers.yaml: fal sync-3 lip-sync at $0.14/s) and R-0039 (allow fal), on the desk.
- The owner adds FAL_KEY to `.env` "tomorrow". Agents can't read or edit `.env`, and never open
  credential links. Verify it only with `scripts/studio providers`.
- The owner records the scene 1 lines on the desk's "Record dialogue lines" page; 1.3, 1.4 and 1.5a
  matter first.

## Next actions, in order

1. DONE: the batch-2 keyframes are committed (contact sheet `production/inbox/sc01-batch2-frames.jpg`).
   Prompts are in `prompts/t001.md`. Spec durations are now the take length (4 or 5 s; the edit
   trims to screen time). Spec requests R-0040 to R-0048 are filed (caps total $20; one take of
   each is about $6). Waiting for the owner on the desk.
2. Generate with `--prompt-file production/scenes/sc01/shots/<sh>/prompts/t001.md --resolution 720p`,
   adding `--param generate_audio=true` for sh030, sh040 and sh050 only. Fallbacks are in each
   shot's strategy notes (sh050: `--ignore-role last_frame`; sh080 may justify seedance-2.5).
3. After the owner approves them: generate one take each (at most 2 jobs in parallel); the
   continuity reviewer (`--model openai/gpt-6.2-sol#medium`, passed explicitly) reviews; then take
   requests. The editor extends the timeline.
4. Dialogue: once FAL_KEY is set and R-0038 and R-0039 are approved, run a lip-sync pass on the
   dialogue takes with the owner's newest recording (spec bump to add `source_video` and `audio`
   inputs). The editor mixes the owner's voice and mutes Seedance's guide audio.

## Known issues

- The cinematographer's permission to write `shots/*/prompts/` (`.opencode/opencode.jsonc`)
  doesn't take effect, probably because the generated agent file's rules are applied after it.
  The director moves prompts from `keyframes/` or `references/` into `prompts/`.
- Storyboards live in `references/storyboard-v1.png` but aren't in the spec, because the schema
  has no `storyboard` role. The animatic tool shows stills only and can't play takes.
- zsh: write `${var}` before a `:` (zsh reads `$var:e` and `$var:l` as modifiers).

## Budget

Approved $110 (R-0003 $10, R-0036 $100); charged $3.40; $106.60 remaining.

## Running unattended

- The review desk server and the opentunnel route. Stop with `scripts/review-desk stop`.
