<p align="center">
  <img src="docs/banner.jpg" alt="Ghosted: clay letters spell the title along the back of a mustard couch. Greg, a black shadow demon with red eyes, creeps in from the left while Kathy slouches on the right with a bowl of cereal, unimpressed." width="100%">
</p>

# Ghosted

**A claymation-style comedy-horror short about dating with baggage.**

Kathy's apartment is haunted by her own demon, Greg. Every date ends the same way, until she meets
a man who brings his own demon, one he has made peace with.

Greg rattles the closet, opens the drawers and climbs the walls. Her dates are terrified. Kathy
stopped being scared of him a long time ago, so she treats him like a pest: an eye roll, a tug on
the ear, and a sticky note that says "Please stop."

| <img src="production/assets/characters/kathy/v001/hero.png" alt="Kathy in her mauve hoodie, holding a chipped mug" width="260"> | <img src="production/assets/characters/greg/v001/rest.png" alt="Greg, a slouching black clay demon with red eyes" width="260"> | <img src="production/assets/characters/reverend-miles/v001/hero.png" alt="Reverend Miles in a cardigan and clerical collar" width="260"> |
| :---: | :---: | :---: |
| **Kathy**<br>Deadpan. Has had it. | **Greg**<br>Her demon. Scary until she walks in. | **Reverend Miles**<br>Exorcist. On her speed dial. |

## About the project

Ghosted is a just-for-fun learning project: making a short film of about four and a half minutes
with AI tools, one shot at a time. The clay look is generated; there are no physical puppets.

- **People decide, agents do the legwork.** AI agents play the studio crew (director, storyboard
  artist, art director, cinematographer, animator, continuity supervisor and editor). The owner
  makes the creative calls and approves the designs, shots, takes and budget.
- **Stills** (designs and keyframes) are made with ChatGPT image generation. **Video** is generated
  with Seedance through OpenRouter, then cut together with FFmpeg.
- **Everything is written down.** Decisions, prompts, approvals, reviews and costs are files in
  this repository.

The film is in production, starting with scene 1 of 6. See the
[status board](production/STATUS.md) for where each shot stands.

## Look around

> [!WARNING]
> The script, shot list, status board and style guide give away the ending.

| Path | What's there |
| --- | --- |
| [`production/script.md`](production/script.md) | The script and shot-by-shot breakdown |
| [`production/STYLE_GUIDE.md`](production/STYLE_GUIDE.md) | The look: clay, palette, lighting, camera, characters |
| [`production/assets/`](production/assets) | Versioned character and set designs |
| [`production/scenes/`](production/scenes) | Every shot: its spec, keyframes, prompts, takes and reviews |
| [`production/decisions/`](production/decisions) | What was decided, and why |
| [`production planning/`](production%20planning) | The original story, shot list and art direction |
| [`assets/`](assets) | The original design images |
| [`AGENTS.md`](AGENTS.md) | The rules the AI agents follow |

Video and audio files aren't stored in git, so a clone has the records and still images but not
the footage.

## Tooling

The production runs on a small command-line tool that needs Node.js 22 or newer. These commands
only read the records:

```sh
scripts/studio status   # the shot board, budget and what's next
scripts/studio cost     # what has been spent, per shot
scripts/studio --help   # everything else
```

`scripts/studio` also generates paid video, so read [`AGENTS.md`](AGENTS.md) before going further.
