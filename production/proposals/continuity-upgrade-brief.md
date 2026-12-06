# Brief: make the animation studio catch continuity errors between shots

For a separate session working in the `ai-marketplace` repository (`~/projects/ai-marketplace`),
plugin `plugins/animation-studio`. Written by the Ghosted director on 2026-12-06 from what went wrong
in this production's scene 1. Everything you need is here; the evidence paths are in
`~/projects/ghosted` (read-only for you).

## The problem

The owner watched the first full cut of a 22-shot scene and found continuity errors that the studio
should have caught. By then every shot had been generated, reviewed and approved, so each fix is a new
frame, a new approval and a paid retake. Nine shots are being redone.

Three of the notes were plain continuity errors. The reviewer had **seen all three**:

| Cut | What's wrong | What the reviews said | What happened |
| --- | --- | --- | --- |
| 1.4 to 1.5a | He's leaning his head on his hand, then upright with his hands on his knees | `sh040/reviews/t002-r1.yaml`: a **major** finding, "test the cut before locking", recommendation escalate. Noted again in `sh050/reviews/t002-r1.yaml` and `t004-r1.yaml`; by `t010-r1.yaml` it had become "a small pose reset", continuity **pass** | The director told the owner the cut held and recommended approval. It didn't hold |
| 1.5b to 1.6 | A phone appears in his hand | `sh060/reviews/t006-r1.yaml`: "the phone pickup is elided on the cut in". `sh055/reviews/t004-r1.yaml`: next shot "already into the phone/hair action" | Recorded in a check note, never raised as a finding |
| 1.3 to 1.4 | He's beside her in the corner of one shot, settled back with a propped head in the next | `sh030/reviews/t006-r1.yaml`: his pose "cannot be tracked from this crop", continuity **pass** | Nobody looked again |

More of the same, found while applying the notes:
- 1.10 to 1.11: his eyeline flips and a pillow is suddenly in his arms. Noted in
  `sh110/reviews/t002-r1.yaml`, not acted on.
- 1.15b to 1.16: two characters swap sides and closed closet doors are open. `sh155/reviews/t012-r1.yaml`
  calls it "a deliberate time skip if used" and passes it.
- A drawer that opens by itself in 1.9 is shut in later shots.

And errors inside frames that every check missed:
- A last keyframe gave a character three arms. Every take copied it. The owner found it.
- A last keyframe gave a character two pupils in one eye. The owner found it.
- A piece of a character's face, left over from compositing, sits on a kitchen cabinet in two approved
  shots. It survived several reviews and a dedicated anatomy audit.

The owner's other notes (cutting shots, restaging a scare, a faster entrance) are directing choices.
A reviewer can flag "this stalls" or "this gives the reveal away early", but don't expect it to replace
the owner there.

## Why it happened

1. **Reviews are bound to one take, and neighbours usually don't exist yet.** Of 44 reviews in the
   scene, the continuity check was `uncertain` in 22, mostly because no neighbouring take was approved.
   Nothing reopens an uncertain cut when the neighbour arrives, and nothing counts the open ones.
2. **Nobody reviews the assembled sequence.** There is no such assignment, no manifest for it, and the
   reviewer may only write under `shots/*/reviews/`. The animatic and the draft cuts went straight to
   the owner.
3. **Keyframes are never checked against each other before money is spent.** All the errors above were
   already visible in still images that cost nothing to redraw.
4. **The specs don't record state.** Nothing says how a character enters and leaves a shot: pose, hands,
   what they hold, where props are. Each shot is drawn from its own description.
5. **Noticing isn't raising.** Jumps were written into a check note with an excuse ("plausible",
   "elided", "small reset") while the check said pass.
6. **The director could wave a finding away** without evidence, and did.
7. **No counted anatomy check and no background sweep.** Reviewers look where the action is.

## What to change

Design it as you see fit; these are the outcomes, in priority order.

### 1. Cut review as a first-class job (continuity-supervisor, `studio-continuity`)
A second kind of review, for a run of shots rather than a take:
- For every shot, the first and last frame **as used in the edit** (after trims), and a state table for
  every character, including those partly visible or out of focus: posture, position in the set, facing,
  eyeline, each hand, what is held, expression. Then props, doors, drawers, lights and light color.
- Compare each shot's end with the next shot's start. Every difference is *shown*, *plausible in the
  time that passed*, or *unexplained*. An unexplained change of pose, or a prop appearing in or leaving
  a hand, is at least a **major** finding. A change of camera angle is not an explanation, and neither is
  "can't be seen in this crop" when the other side of the cut shows it.
- Track each character and prop through the whole sequence, not only across neighbours.
- Cause, effect and pace: does each person react to what just happened; does a shot repeat or stall?
- It must work on whatever exists: storyboards, keyframes, takes, or a mix.

### 2. Run it at three gates (director, `studio-direction`)
1. On the boards, before the owner reviews the animatic.
2. **On the keyframes of a batch plus its neighbours, before any spec request is filed.** This is the one
   that saves money.
3. On every assembled draft cut, before the owner sees it.

The director may not dismiss a blocking or major continuity finding on their own say-so: fix it, show
frames that disprove it, or put it to the owner in plain words.

### 3. State in the shot contract (storyboard-artist, cinematographer, shot schema)
An entry state and an exit state per character and key prop, where a shot's exit equals the next shot's
entry unless the spec says what changes in between. Keep it optional or versioned so existing productions
stay valid. Prefer giving one cinematographer a whole run of shots, and have them check each new frame
against its neighbours before attaching it.

### 4. Tooling (`templates/managed/scripts/studio-lib`, schemas)
- A command that builds a cut sheet for a scene or timeline: last and first frames side by side for each
  cut, full size, using the edit's trims when there is a timeline.
- A manifest for sequence reviews, bound by hash to what was reviewed, and a place the reviewer may
  write it.
- `check` and `status` list cuts that are unreviewed, uncertain, or stale because a neighbour changed.
- `request timeline` refuses to lock a cut without a finished, current sequence review. Consider a
  warning, not a refusal, on `request spec`.

### 5. Every image review: counted anatomy and a background sweep
- Count arms, hands, fingers, legs, eyes and pupils per character at full resolution, confirm that each
  limb joins the body, and record the counts. Keyframes get this **before** they are attached, because
  video models copy the end frame.
- Then look at everything that isn't a character: stray body parts, compositing leftovers, duplicates.
- This project added an anatomy rule to its own `AGENTS.md`; move the idea into the plugin.

## Constraints
- Follow `~/projects/ai-marketplace/AGENTS.md`. Edit `definitions/` and skills, never the generated files;
  run `node scripts/generate-agents.ts`, then `scripts/check`. Keep versions in step across manifests.
- Nothing project-specific may ship: no film, character or shot names, no model ids, no machine paths.
  The examples above are evidence for you, not text to copy.
- Keep the reviewer independent: it still can't change media, specs or approvals, or generate anything.
- Keep the agent files short. Put the method in the skill.
- Don't add paid steps. Cut reviews use stills and the reviewer's own vision.
- Don't change anything in `~/projects/ghosted`. Work there is in progress; its director installs the
  update when it's ready.
- Work on a branch and leave a PR or a commit for the owner to review.

## How to know it works
- Tests for the new commands, schemas and gates, in the style of `tests/studio-*.test.ts`.
- A blind trial on real material: `~/projects/ghosted/production/edits/review/sc01-review-v4.mp4` is the
  labeled cut the owner reviewed. A reviewer using only the new skill, and not reading that project's
  decisions, script, specs or old reviews, should find at least the three cuts in the table and the
  stray face fragment (in 1.15a and 1.15b). Report misses and false alarms honestly.
- The Ghosted director ran a first trial with an improvised prompt. If it has finished, its report is
  `~/projects/ghosted/production/scenes/sc01/shots/sh010/reviews/sequence-review-v4.md`. Run yours before
  reading it, then compare.

## Smaller tooling gaps seen along the way (optional, separate change)
- The cinematographer can't write `shots/*/prompts/`, where prompts belong, and a project-level
  permission override in OpenCode didn't take effect.
- `take.yaml` doesn't record `--param` values, so audio on or off isn't in the record.
- Timeline clips given as files skip the approval check, and `render.json` marks them `approved: true`.
- The timeline has no speed change or frame hold, so every retime needs a side file.
- A shot's `budget_usd` cap counts spend from all its spec versions. That's sensible, but the docs and
  `estimate` should say so.
