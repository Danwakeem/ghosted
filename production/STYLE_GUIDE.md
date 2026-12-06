# Ghosted: style guide

Owned by the art director. Every visual decision the owner approves is recorded here, with a
reference to the decision record (production/decisions/) and the canonical assets that show it.
Seeded on 2026-12-04 from the owner's `production planning/ghosted-art-direction.md` (decision
D-0002). Reference stills are in the asset catalog (production/assets/catalog.yaml) as candidate
v1 versions until the owner approves them as canonical.

Production notes added at setup:

- Delivery format is 16:9, 1280x720, 24 fps (D-0001). The stop-motion "on twos" feel (12
  drawings per second) is a look inside the 24 fps delivery, not a different frame rate.
- Stills are made with the Codex CLI on the owner's ChatGPT subscription, or by the owner in
  ChatGPT, then imported through scripts/studio (D-0003). Video is generated with Seedance via
  OpenRouter after a mock rehearsal (D-0003). The Grok-specific sections below are kept as the
  owner wrote them; adapting the prompt kit to Seedance (first and last frame control) is an
  open question (production/decisions/OPEN.md).

The look: a cozy, handmade tabletop apartment that turns cold and sharp only when the demon acts, so every scare is a lighting change and every laugh is a hard cut back to warm.

The prompt kit near the end holds the exact blocks to reuse in every shot prompt. Anything marked **(guess)** is a small detail that can change.

## Material and texture

All claymation, per Dan's reference images: everything on screen, including hair, clothes and the set, is sculpted plasticine over wire armatures. The references mix two finishes, and we use both on purpose: smooth, soft-sculpted faces for character appeal, and rough, tool-carved texture on clothes, hair and set surfaces for that handmade, "you can see the sculptor's tools" feel.

- **Faces**: smooth, matte plasticine with soft, rounded forms and faint thumbprints. Simple painted-bead eyes with clay eyelids, small noses, and a light rosy blush on the cheeks. No glossy, plastic or CG skin.
- **Clothes**: sculpted in clay, not fabric. Knits and hoodies get carved ridge and chevron lines, like a sweater pressed in with a modeling tool.
- **Hair**: chunky sculpted clay locks with deep groove lines, or spiky pinched tufts. Never real hair or fur.
- **Set and props**: clay and painted wood at miniature scale. Surfaces show pinch marks, tool scrapes and slight lumps. Soft, puffy shapes for fabric things like the quilt, pillows and couch cushions.
- **Finish**: matte everywhere except eyes, mugs and the cereal bowl, which get a small specular highlight.
- **Miniature feel**: shallow macro depth of field, warm diffused light, so it reads as a real tabletop set photographed up close.
- **Motion feel**: animated on twos (12 frames per second), with slight frame-to-frame "boil" where clay surfaces shift a little between frames. The demon is the one exception: it moves smoother and wrong, which makes it feel like it doesn't belong.

## Palette

Her world is warm and slightly faded; the demons bring the only cold colors in the film. Blue and green stay out of the apartment, so a cold tint always means "a demon is here." The one exception is Kathy's teal dress in 4.2, which is only seen from across the street.

| Group | Color | Hex | Used for |
| --- | --- | --- | --- |
| Apartment | Mustard | #C99A3B | Couch, throw pillows, lampshades |
| Apartment | Terracotta | #B5653F | Rug, mugs, plant pots |
| Apartment | Faded cream | #EDE3CF | Walls, sticky-note background |
| Apartment | Worn walnut | #6B4A32 | Floor, table, dresser |
| Apartment | Lamp glow | #FFC77A | Practical light color |
| Kathy | Dusty mauve | #9C7A86 | Oversized hoodie |
| Kathy | Charcoal | #3A3638 | Sweatpants, hair |
| Kathy | Warm date dresses | See her dress table | One warm color per date |
| Sticky notes | Neon yellow | #F5E663 | The one loud color in her space |
| Greg | Ink black | #121016 | Body, shadows |
| Greg | Demon red | #E0201B | Eyes, and mouth when it opens |
| Doug | Bottle green | #1F4A2E | Body |
| Doug | Yellow | #F2D43D | Eyes |
| Scare light | Cold blue | #7FB8C9 | Key light during Greg's scares |
| Possessed | Ash gray-green | #A7B3A1 | Date 2's possessed skin |
| Possessed | Pin-white | #F4F6F2 | Frozen wide eyes |

## Lighting: scares vs deadpan

Four main lighting modes carry the film, plus one for Scene 5 below. The joke lives in the hard cut from Scare back to Deadpan, so never fade between them.

| Mode | When | Key light | Fill and shadows | Camera |
| --- | --- | --- | --- | --- |
| Deadpan | Her reactions, breakups, cereal, the everyday | Warm practical lamps (#FFC77A), soft and even, like a sitcom set | High fill, soft short shadows, nothing hidden | Locked off, wide or medium, eye level |
| Scare | The demon acts: flicker, shadow stretch, drawer slides | One hard cold key (#7FB8C9) from low and to the side; lamps flicker or die | Very low fill, long hard shadows up the walls, deep blacks | Slow push-in, slightly low angle |
| Snap-back | The cut to her face when she walks in mid-scare | Deadpan lighting, instantly | Same as Deadpan | Hard cut to a centered, locked-off close-up |
| Possessed | Date 2 while possessed (3.6 to 3.13) | Normal Deadpan lighting on the room | A thin cold rim light (#7FB8C9) on the possessed character only | Same as the scene |

Practical effects to show on screen: a bulb that flickers in steps rather than smoothly, a paper shadow that stretches across the wall, a drawer pulled by an unseen thread.

Scene 5 adds one more mode, **Love bubble** (5.8 to 5.10): a small pool of warm lamp light holds on the couple while the room around them goes cold, strobing blue and green from the demons. Scene 6.2 uses the same split: warm on the couple, cold light only off the monsters.

## Camera and framing

The camera behaves like a bored sitcom camera until the demon shows up.

- **Aspect ratio**: 16:9, confirmed by Dan.
- **Default shot**: wide, locked off, straight-on through the open fourth wall of the apartment, so it reads as a dollhouse.
- **Lens feel**: slightly shallow depth of field, like a real macro lens on a miniature. Background props stay soft but readable.
- **Scares**: the only moving camera in the film is a slow push-in toward the date's face. Exception: 1.11 is locked off, so he can jump out of the frame (D-0025).
- **Comedy beats**: centered close-up on her, dead still, held one beat longer than feels comfortable.
- **Repeat shots**: reuse the same framing for each date's version of a beat (the couch, the cereal table, the door) so the repetition reads at a glance.

## The apartment set

One cramped studio apartment, Unit 4B **(guess)**, seen through an open front wall. Every scene except Scene 4 happens here, so the layout must stay identical from shot to shot.

Layout, as seen from the camera, left to right:

1. **Bed corner**: a low bed with a rumpled mustard quilt, and a dresser beside it whose drawer slides open on its own (1.9).
2. **Couch and lamp**: a small mustard couch, a terracotta rug, and a tall floor lamp with a fabric shade. This lamp is the flicker lamp.
3. **Back wall**: the front door, centered, with a peephole. The sticky notes live on the wall beside it.
4. **Closet**: a tall door beside the front door, where she throws Greg. It needs to rattle on its own.
5. **Kitchenette**: a two-seat table with mismatched chairs, a cereal box, a narrow fridge (Greg hides inside in 3.3), and a dripping faucet.
6. **Bathroom door**: at the far right. A small bathroom insert set (toilet, shower curtain, toilet paper roll) is needed for 3.4 to 3.6.

One window above the couch shows the city as soft, out-of-focus warm dots at night and pale morning light by day.

A second, small set for Scene 4: the flat front of her brick building seen from across the street, with her lit window, the street door and stoop, a streetlamp, and a sky that runs through day and night in time-lapse **(guess)**. Her window is the only thing that changes color: flickering blue, strobing, then black.

| Scene | Dressing changes |
| --- | --- |
| 1. First date | Night. Tidy-ish, one sticky note: "Please stop." Ends with a night-to-morning time-lapse |
| 2. Morning after | Morning light, coffee mug and spill on the table, cereal, a fresh "Please stop" note on the closet |
| 3. Date 2 | Night and day montage, the bathroom insert, groceries, Date 2's guitar left behind |
| 4. The revolving door | Exterior set only |
| 5. The twist | Night. Popcorn bowl on the couch; the room is trashed behind them by the end (books on the floor, drawers open, TV static) |
| 6. Final beat | Morning. Two cereal bowls, dishes in the sink, the room still a little wrecked |

## Character designs

Every character gets one silhouette and one signature color, so a viewer can tell them apart in a single frame, even in the tiny figures of the Scene 4 exterior. Puppets are about 1:4 head-to-body, slightly big-headed. Cast and shot numbers follow the Shot beats tab of the [story doc](https://claude.ai/artifact/5R94r2xo2AbQL1JiZ19WmQ).

### Kathy

Late twenties, small and slouched, the most "normal" design in the film so the chaos plays off her.

- **Everyday look**: oversized dusty mauve hoodie that swallows her hands, its folds carved into the clay, charcoal sweatpants, fuzzy slippers, a messy sculpted clay bun with groove-line texture and a pen stuck in it.
- **Date-night looks**: a different dress color and a slightly different style on every date, always semi-sexy but PG: nothing sheer, nothing short. Hair comes down from the bun into loose sculpted waves. The lineup is in the table below.
- **Face**: round, smooth clay face with a light rosy blush, small nose, heavy half-lowered eyelids almost all the time. Her one real smile is saved for shot 5.4; it needs its own replacement face.
- **Props**: a chipped terracotta mug, a cereal bowl, a sticky-note pad, a phone with Reverend Miles at the top of her favorites.
- **Acting**: minimal. Slow blinks, a flat mouth, eye rolls, one-shoulder shrugs, sighs you can see.

Dan picked the dress colors on 2026-12-04. Styles for Dates 3 to 5 and the match are my picks **(guess)**.

| Date | Shot | Dress | Color |
| --- | --- | --- | --- |
| Date 1 | 1.13 | Fitted knee-length slip dress, thin straps, small gold hoops | Red (#B3242E) |
| Date 2 | 3.1 | Wrap dress with short flutter sleeves | Mustard (#D4A12A) |
| Date 3 | 4.2 | Off-the-shoulder sweater dress | Teal (#2E7D7A) |
| Date 4 | 4.3 | Sundress with a square neckline | Lavender (#B6A3D4) |
| Date 5 | 4.4 | Little black dress with cap sleeves, pearl earrings | Black (#1A1A1A) |
| The match | 5.1 | Soft midi dress with her mauve hoodie thrown over it, the first time she dresses like herself on a date | Burgundy (#6E1F2F) |

### Greg (her demon)

A black shadow creature with red eyes that stands for her own issues. At rest it loosely echoes her shape; when it's trying to scare someone it shape-shifts into whatever is scariest. It is terrifying when it's alone with a date and pathetic once she's in the room.

- **Body**: all-black plasticine, a matte ink black that looks like a hole in the frame. Its edges are smeared and pulled into thin wisps, like clay dragged by a thumb, and they shift every frame so it never looks fully solid.
- **Eyes**: two glowing red eyes (#E0201B). No other features until it opens its mouth to scare, and then a jagged mouth glows the same red.
- **Resting shape**: a loose, slouched echo of Kathy, about a head taller, with a hint of her messy bun. It doesn't have to be a perfect silhouette of her.
- **Ear**: one small, pointed clay ear on the side of its head, sturdy enough for her to grab and drag it by (shot 1.15).
- **Scare shape-shifting** (Scenes 1 and 3): it stretches up the wall and over the date, and its shape keeps changing: arms splitting into extra arms, fingers lengthening into claws, the head widening into a huge red-eyed mask. Each shift is a few frames of clay smearing into the new shape.
- **Light**: always brings its own cold blue light (#7FB8C9). It is never lit warm.
- **Sulking state** (1.15, 5.11): shrinks back down to roughly her height, slouched with crossed arms, red eyes dim and droopy, edges limp.
- **Battered state** (6.5): small and slumped on the couch with a white clay bandage and a black eye **(guess)**.

### Doug (the match's demon)

The match's demon. Same smeared-clay build as Greg so viewers see they're the same kind of thing, but a completely different body: tall, person-shaped and unsettling.

- **Shape**: roughly the shape of a thin person, standing upright, with very long, many-jointed fingers that hang to its knees.
- **Legs**: horse legs, bent backward at the knee and ending in small dark hooves that click on the floor.
- **Body**: deep bottle-green plasticine (#1F4A2E) with smeared wisp edges, like Greg's.
- **Eyes**: two glowing yellow eyes (#F2D43D) and a small, closed, almost polite mouth.
- **Light**: brings its own sickly green rim light, the only green light in the film.
- **Acting**: mild until it teams up with Greg in 5.7, then just as chaotic. Same sulking and battered states as Greg.

### Monster form (shot 6.2)

Both demons' last try, as gross and inhuman as they've ever been. This is the one time the film goes full creature.

- **Shape**: their owners' outlines melt and stretch. Limbs get too long and bend the wrong way, and jaws unhinge into wide mouths ringed with small, uneven clay teeth.
- **Texture**: wet, glossy ooze, the only glossy clay on a character in the film. Thick drips run off them and pool on the kitchen floor, in strands like stretched clay or slime.
- **Color**: they keep their colors so we know who is who: Greg in glossy black with red eyes and a red mouth glow, Doug in glossy bottle green with yellow eyes and long dripping fingers on horse legs.
- **Light**: the room stays warm on the couple; the cold blue and green light comes only off the demons.
- **Exit (6.3 to 6.4)**: a squash-and-stretch smear as the kick and the slap land, then they fly out of frame.

### Reverend Miles

A tired, kindly older priest who treats exorcisms like a plumber treats a regular call-out.

- **Silhouette**: short and round, slightly stooped.
- **Face**: bald on top with fluffy, deeply carved white side hair and bushy eyebrows, like the carved sailor bust in Dan's references, and half-moon glasses low on his nose.
- **Clothes**: an oatmeal knit cardigan (#CDB891) with carved ridges over a black clerical shirt and white collar.
- **Props**: a worn brown leather bible and a small silver cross.
- **Acting**: slow, unhurried, a little bored. He packs up like he's done this a hundred times (3.14).

### The dates

Each date is a strong type with one bold color, so the repetition reads at a glance.

| Who | Scenes | Look | Signature color | Notes |
| --- | --- | --- | --- | --- |
| Date 1 | 1, 2 | Neat and preppy: tidy side part, tucked-in button-up, khakis, earnest smile | Forest green (#3F6B4A) | Needs a second head for 2.1: wild hair, dark eye bags, sleepless wreck |
| Date 2 | 3 | Musician: slouchy rust-red knit beanie, shaggy hair, band T-shirt, guitar case **(guess)** | Rust red (#B5472B) | The only date who gets possessed; leaves his guitar behind |
| Date 3 | 4 | Tough guy: black leather jacket, black beanie, full carved beard, heavy boots | Black leather (#1E1C1C) with silver zips | Screams surprisingly high |
| Date 4 | 4 | Clean-shaven gym guy: huge muscles, tight tank top, athletic shorts, sneakers | Hot red (#D0392B) | Runs out wearing a lampshade |
| Date 5 | 4 | Business suit: navy suit, tie, briefcase, slicked hair | Navy (#26365C) | Runs out in his socks |
| The match | 5, 6 | Calm and a little goth: black turtleneck, dark slim trousers, relaxed half-smile, hands in pockets **(guess)** | Pale lavender accents (#B9A7D6) | Rested and calm the morning after, the opposite of Date 1 |

### The possession look (Date 2, shots 3.6 to 3.13)

The same puppet changed in three ways, so viewers see it is the same person gone wrong.

- **Replacement head**: ash gray-green skin (#A7B3A1), wide pin-white eyes with tiny pupils, mouth in a flat line.
- **Posture**: stiff and perfectly upright, arms at his sides.
- **Signature gag**: head turned all the way backward (3.8).
- **Clothes**: unchanged, beanie and all.

## What we take from Dan's references

Dan shared three claymation images on 2026-12-04, showing four characters. Each one feeds a different part of the look.

| Reference | What we borrow | What we leave |
| --- | --- | --- |
| Carved bust of an old sailor with a pipe | Tool-carved texture on knits, hair and beards; matte, earthy paint | The realistic, heavily detailed face |
| Bearded man on a red clay mesa under puffy clay clouds | Warm terracotta and mustard palette; puffy, soft clay shapes; tabletop miniature depth of field | The outdoor fantasy setting |
| Smooth pastel girl with a guitar | Simple round faces, bead eyes, rosy cheeks, clean silhouettes | The glossy finish and the busy, crowded framing |
| Rough-sculpted boy with a paintbrush | Spiky pinched clay hair, worn and lumpy clothes, a lived-in workshop feel | Nothing; this is closest to the target |

The target sits between the last two: the girl's simple appealing faces with the paintbrush boy's rough, handmade surfaces.

## Grok project instructions

Paste this into a Grok project's instructions, then upload every reference still (keeping the file names) and, if you can, an export of the Shot beats tab. After that, give Grok a shot number and description and it answers with a start-frame prompt and a video prompt. About 690 words.

```
You are the art director for GHOSTED, a 4-minute claymation stop-motion comedy-horror short. Help me turn shots from the shot list into (1) a 16:9 start frame and (2) a short video prompt, one shot at a time. The attached reference images are the source of truth for how everything looks: match them exactly and never redesign a character or set.

STORY: Kathy lives with her own demon, Greg, who stands for her baggage. She stopped being scared of him long ago and is only annoyed. Her dates get terrified, possessed or run off, and she calls Reverend Miles to exorcise them. Then she meets the match, who has his own demon, Doug. They fall for each other, ignore both demons, and in the end let them stay.

CHARACTERS (reference file names):
- Kathy (kathy-everyday, kathy-smile, kathy-date1-red, -date2-mustard, -date3-teal, -date4-lavender, -date5-black, -match-burgundy): small, slouched, heavy half-lowered eyelids, flat deadpan mouth. Mauve hoodie at home; a different dress per date. She only truly smiles in shot 5.4.
- Greg (greg-rest, greg-scare, greg-sulk, greg-battered): matte black clay shadow creature, glowing red eyes, wispy smeared edges, bun-shaped lump and one pointed ear. Shape-shifts (taller, extra arms, claws, huge red-eyed mask mouth) only when scaring. Always brings cold blue light.
- Doug (doug-rest, doug-sulk, doug-battered): the match's demon. Thin, green clay, person-shaped, very long fingers, horse legs with hooves, glowing yellow eyes, polite little mouth. Green rim light.
- Monster forms (monsters): Greg and Doug in Scene 6: oozing, drippy, toothy clay.
- Reverend Miles (reverend-miles): short, round older priest, white side hair, half-moon glasses, cardigan over clerical collar, bible and cross. Tired and routine.
- Date 1 (date1, date1-morning): preppy, green button-up, khakis. Morning version is a sleepless wreck.
- Date 2 (date2, date2-possessed): musician, rust-red beanie, guitar case. Possessed: gray-green skin, pin-white eyes, stiff, head turned backward.
- Dates 3-5 (date3, date4, date5): tough guy in leather and beard; gym guy in red tank; man in navy suit.
- The match (the-match): calm, slightly goth, black turtleneck, lavender accents.

SETS: apartment-night, apartment-morning, apartment-scare (studio apartment seen like a dollhouse: bed and dresser, mustard couch and floor lamp, front door with sticky notes, closet, kitchenette, bathroom door), bathroom, building-dusk and building-night (Scene 4 exterior). Keep the layout identical in every shot.

STYLE RULES FOR EVERY IMAGE AND VIDEO:
- Handmade claymation: matte plasticine over wire armatures, visible thumbprints and tool marks, sculpted clay hair and clothes, chunky simple shapes. Never photoreal, smooth CGI, glossy plastic, anime or 2D. No text on screen.
- Miniature tabletop set filmed with a macro lens, shallow depth of field, 16:9.
- Motion is choppy stop-motion at 12 frames per second with slight clay boil.
- Warm faded palette (mustard, terracotta, cream, walnut). Cold blue or green light only comes from the demons.
- Lighting modes: DEADPAN = warm, even lamp light, locked-off camera (comedy beats). SCARE = warm lamps off, one cold blue light from low on one side, long natural shadows cast only by real objects, slow push-in. SNAP-BACK = hard cut to deadpan light on Kathy's unimpressed face. LOVE BUBBLE (Scene 5) = warm pool of light on the couple while the room around them goes cold.

WHEN I GIVE YOU A SHOT (number and description):
1. Restate it in one line and say which reference images to use.
2. START FRAME: write a prompt for a single 16:9 still of the shot's first moment, combining the named references. Leave out anything that appears later in the shot (for example, keep Greg hidden if he reveals himself mid-shot).
3. VIDEO PROMPT: under about 120 words. Lead with the action and one camera move in the first 20-30 words, then the lighting mode, then a short style line. Describe any character who is not in the start frame in full, since the video can't see their reference. End with "AUDIO:" listing sounds and any spoken lines in quotes, and "No music" unless the shot calls for music.
4. Suggest a clip length (most shots 3-8 seconds).
If I share a result and give notes, revise both prompts to fix it. Keep answers short and ready to paste.
```

## Prompt kit for the video agent

Written for Grok Imagine, which makes clips of up to 15 seconds with sound and spoken dialogue in the same pass ([Scenario guide](https://help.scenario.com/articles/5410526625-grok-imagine-video-a-guide-to-ai-motion-creation), [Replicate guide](https://replicate.com/blog/grok-imagine)). Check the clip length and resolution your Grok subscription allows in the app, since those guides cover the API.

How to use it with Grok:

1. **Make character stills first.** Use the ChatGPT prompts in the section above to make a still of each character and set, and keep the ones you like. These are your reference images.
2. **Animate from a still.** For each shot, start from a still (a character reference or a frame you built of the set) and use image-to-video. Grok follows the image for the look, so the prompt only needs to describe what moves and what we hear.
3. **Build each prompt in this order:** the action and the one camera move first (Grok reads the first 20 to 30 words most closely), then the lighting block, then the style block and guardrails, then an AUDIO line with spoken lines in quotes.
4. **One shot per clip, one camera move per clip.** Grok holds the camera still unless you ask it to move, which suits our locked-off comedy shots.
5. **Set 16:9** in the app. With image-to-video the clip takes the shape of the starting image, so make the stills 16:9 too.

Grok has no negative-prompt field, so the old negative prompt is now a guardrails line written as positive rules.

### Style block (every shot)

```
Handmade claymation stop-motion, 16:9. Everything is sculpted matte plasticine over wire armatures: characters, clothes, hair, furniture and props. Smooth, soft-sculpted faces with faint thumbprints, simple bead eyes and light rosy cheeks. Clothes and hair are tool-carved clay with visible groove lines and ridges. Miniature tabletop set filmed with a macro lens, shallow depth of field. Choppy stop-motion movement at 12 frames per second with slight clay boil between frames. Warm, slightly faded palette of mustard, terracotta, cream and walnut brown.
```

### Set block

```
APARTMENT: a cramped clay studio apartment seen straight-on through an open front wall, like a dollhouse. Left to right: a low bed with a puffy mustard quilt and a small dresser; a mustard couch on a terracotta rug beside a tall fabric-shade floor lamp; the front door centered on the cream back wall with neon-yellow sticky notes beside it; a closet door; a small kitchenette with a two-seat table, mismatched chairs and a dripping faucet; a bathroom door at far right. A window above the couch shows the city outside.

BUILDING EXTERIOR: the flat clay front of a small three-story brick apartment building, seen straight-on from across the street. Her lit window on the second floor, a street door with a stoop below, a streetlamp and a parked clay car. A sky that changes from day to night.
```

### Character blocks

```
KATHY (EVERYDAY): a small, slouched clay woman in her late twenties with a round smooth face, light rosy blush, heavy half-lowered eyelids and a flat unimpressed mouth. Oversized dusty mauve hoodie with carved folds that swallows her hands, charcoal sweatpants, fuzzy slippers, messy sculpted charcoal bun with a pen stuck in it.

KATHY (DATE NIGHT): the same clay woman with her hair down in loose sculpted waves, wearing [DRESS]. Tasteful and PG, nothing sheer or short.
  Date 1: a fitted knee-length red slip dress with thin straps and small gold hoop earrings.
  Date 2: a mustard wrap dress with short flutter sleeves.
  Date 3: a teal off-the-shoulder sweater dress.
  Date 4: a lavender sundress with a square neckline.
  Date 5: a little black dress with cap sleeves and pearl earrings.
  The match: a burgundy midi dress with her mauve hoodie thrown over it.

GREG (KATHY'S DEMON): a shadow creature of matte all-black plasticine with two glowing red eyes and no other features. Its edges are smeared into thin clay wisps that shift every frame. At rest it is a slouched shape a head taller than Kathy, loosely echoing her messy bun, with one small pointed ear. When it scares someone it shape-shifts: stretching up the walls, sprouting extra arms and long claws, its head widening into a huge red-eyed mask with a jagged glowing red mouth. Always lit by its own cold blue light, never warm.

DOUG (THE MATCH'S DEMON): a tall, thin, person-shaped creature of deep bottle-green plasticine with smeared clay-wisp edges, very long many-jointed fingers that hang to its knees, and backward-bending horse legs ending in small dark hooves. Two glowing yellow eyes and a small closed polite mouth. A faint sickly green rim light.

MONSTER FORM (add to GREG or DOUG): the demon melts into an inhuman creature of wet, glossy, oozing clay, limbs too long and bent the wrong way, jaw unhinged into a wide mouth of small uneven clay teeth, thick drips stretching off it and pooling on the floor. Keeps its own colors and eye glow.

REVEREND MILES: a short, round, slightly stooped older clay priest, bald on top with fluffy carved white side hair, bushy eyebrows and half-moon glasses. Oatmeal knit cardigan over a black clerical shirt and white collar, holding a worn brown leather bible and a small silver cross. Calm, tired, routine.

DATE 1: a clay man with a neat side part, earnest smile, tucked-in forest green button-up and khakis.
DATE 1 (MORNING AFTER): same man, sleepless wreck: wild hair, dark eye bags, gripping a mug.
DATE 2: a clay musician with a slouchy rust-red knit beanie, shaggy hair, band T-shirt and a guitar case.
DATE 3: a tough-looking clay guy in a black leather jacket with silver zips, black beanie, full carved beard and heavy boots.
DATE 4: a clean-shaven clay gym guy with huge muscles, a tight hot red tank top, athletic shorts and sneakers.
DATE 5: a clay man in a navy business suit and tie with slicked hair and a briefcase.
THE MATCH: a calm, slightly goth clay man in a black turtleneck and dark slim trousers, relaxed half-smile, hands in his pockets, pale lavender accents.

POSSESSED (DATE 2 only): same outfit, but ash gray-green skin, wide pin-white eyes with tiny pupils, a flat-line mouth, stiff upright posture, head turned all the way backward. A thin cold blue rim light on him only.
```

### Lighting blocks

```
DEADPAN: warm, even, soft practical lamp light like a cozy sitcom set, high fill, short soft shadows, locked-off camera.

SCARE: the warm lamps flicker in steps and die; one hard cold cyan key light from low and to the side; long hard shadows climb the walls; deep blacks; slow camera push-in.

SNAP-BACK: hard cut to warm, even deadpan light, centered locked-off close-up, held one beat too long.
```

### Guardrails line (every shot)

```
Keep it handmade clay: matte surfaces, visible fingerprints, sculpted clay hair and clothes, choppy stop-motion movement. Not live action, not smooth CGI, not glossy plastic, not anime or 2D. No text or captions on screen. Hands have four or five clay fingers. The apartment stays warm; cold blue or green light only comes from the demons.
```

### Test shot: 1.11, start to finish

Grok animates from one starting image, so build the opening frame in ChatGPT first, then animate it in Grok.

1. In the ChatGPT project, start a new chat, upload `apartment-scare.png` and `date1.png`, and send the frame prompt below. Greg stays out of this frame, because he only appears partway through the shot. Save the result as `shot-1-11-start.png`.
2. In Grok, open Imagine, upload `shot-1-11-start.png`, switch to video, paste the Grok prompt below and generate. The clip takes the shape of the image, so it stays 16:9.
3. Make 2 or 3 versions and keep the best. Grok only sees Greg in words here, so the prompt describes him in full; regenerate if he comes out off-model. If the clay look slips, add the guardrails line to the end of the prompt.

Superseded 2026-12-06 (D-0025): the steps and prompts in this section are the old 1.11 test, kept for the record. Don't reuse them. In the film, Date 1 has his phone (no pillow) and stares screen left at the open drawer. Greg rises behind his left shoulder (screen right) and puts a hand on it, and Date 1 leaps straight up out of the frame. The camera is locked off on the couch. The current staging is in `sc01-sh110`'s spec.

Frame prompt (ChatGPT):

```
Make a 16:9 still from the film using the apartment from the first image and the man from the second. Camera low and close, at couch-cushion height, as if the viewer is sitting right next to him on the mustard couch. Medium close-up of the man from the chest up, angled three-quarters toward the camera, sitting stiffly, clutching a throw pillow, eyes wide and darting, frozen with fear. His left shoulder and upper arm are nearest the camera, with a stretch of dark, empty wall behind them. The room is dim, lit by cold blue scare lighting from low on one side, with the warm lamp off and soft natural shadows. Keep the shallow depth of field so the room behind him is softly blurred but recognizable. Nothing else in the frame: no creature, no shadows of one. Same clay puppet look. No text.
```

Grok prompt:

```
Very slow, steady push-in toward the frightened clay man sitting frozen on the couch, as if the viewer is sitting right next to him. For the first few seconds nothing else happens: he trembles, swallows hard, and his eyes dart sideways. Then, in the dark behind his left shoulder, two small glowing red eyes open. A black clay shadow creature slowly peeks out over his left shoulder: matte ink-black plasticine with smeared, wispy clay edges, a messy bun-shaped lump on its head, one small pointed ear, and no features except the glowing red eyes. Long black clay fingers curl slowly over his left upper arm. The man freezes completely and doesn't turn around. Handmade claymation stop-motion, choppy movement at 12 frames per second, matte plasticine with visible thumbprints, cold blue light.
AUDIO: near silence, the man's shaky breathing, a nervous gulp, then a low hum rising as the eyes open and a faint wet clay squelch as the fingers curl over his arm. No music, no dialogue.
```

### Example: Scene 1, the scare shot

```
Shot 1.11. Locked-off medium close shot of Date 1 on the couch, phone in hand, staring screen left at the open drawer. Behind his left shoulder (screen right) GREG, a black clay shadow creature with glowing red eyes, rises silently and puts a black clay hand on his shoulder. He leaps straight up out of the top of the frame, dropping the phone. The camera stays on the couch and on Greg.
SCARE lighting: the floor lamp is dead and the only light is Greg's cold blue, long hard shadows climb the walls, the dresser drawer hangs open.
[STYLE BLOCK] [GUARDRAILS] [DATE 1] [GREG]
AUDIO: the man's breathing, a low hum rising, a soft clay squelch as the hand lands, then a yelp and the phone hitting the rug. No music.
Starting image: Date 1 reference still on the couch. 5 seconds.
```

### Example: Scene 1, the snap-back

```
Shots 1.14 to 1.15. Locked-off wide shot. Kathy, in her red date dress, rolls her eyes, marches across the room, grabs GREG by his small ear and drags him toward the closet while he flails and shrinks.
SNAP-BACK lighting: warm, even lamp light, instantly.
[STYLE BLOCK] [GUARDRAILS] [KATHY (DATE NIGHT), Date 1 dress] [GREG]
AUDIO: Kathy, flat and annoyed: "Oh my god. Not now." A squeaky demon whine, quick footsteps. No music.
Starting image: Kathy reference still in the bathroom doorway. 6 seconds.
```

### Example: Scene 6, monster form

```
Shots 6.2 to 6.4. Slow push-in on Kathy and the match washing dishes side by side at the kitchenette, chatting. Behind them GREG and DOUG creep up in MONSTER FORM, oozing and dripping onto the floor, jaws open. Without looking, in perfect unison, the match kicks DOUG and Kathy slaps GREG; both demons smear and fly out of frame, and the couple keeps washing dishes.
DEADPAN lighting on the couple; cold blue and green light only off the demons.
[STYLE BLOCK] [GUARDRAILS] [KATHY (EVERYDAY)] [THE MATCH] [GREG] [DOUG] [MONSTER FORM]
AUDIO: running water and clinking dishes, wet squelches and a building hum, then a thwack and a smack, a distant crash. No music.
Starting image: the couple at the sink. 8 seconds.
```
