# LootStrike Asset Pack

Pixel-art sprites for a side-scrolling action RPG: playable characters,
enemies, bosses, weapons and spell effects. Everything is animated and
game-ready.

**The characters are deliberately unnamed.** They are `char_01` … `char_54`.
Pick your own classes, names and roles for them — the art does not commit
you to any particular setting.

## Contents

| Folder | What | Count |
|---|---|---|
| `characters/` | Playable humanoids, 12 animations each | 54 |
| `enemies/` | Regular enemies, 4–5 animations each | 17 |
| `bosses/` | Large bosses, 5 animations each | 8 |
| `weapons/` | Weapon icons — swords, axes, bows, staves, spears, daggers, maces | 455 |
| `fx/skill/` | Full-screen spell effects, frame-by-frame | 20 |
| `fx/anim/` | Small effects — arcs, bursts, auras, sparks | 34 |
| `fx/sigil/` | Static magic circles and runes | 56 |
| `fx/hit/` | Impact effects, 64 px | 4 |

783 animations and 3581 individual frames.

Character animations: `idle` `walk` `run` `jump` `fall` `land` `dodge`
`attack1` `attack2` `attack3` `hurt` `death`.

## Two ways to use the sprites

**1. Strips.** `characters/char_01/idle.png` is one horizontal strip of
equally sized frames. No padding, no trim, no packing: frame *n* sits at
`x = n * frame_width`.

**2. Individual frames.** The same frames, already cut, in
`characters/char_01/frames/idle_00.png`, `idle_01.png`, …

Strips and frames are aligned identically. Within one character every frame
uses the same cell size and the same footing, so you can switch animations
without the sprite jumping.

## The original sheets are a separate download

*LootStrike Asset Pack — Original Sheets* holds the 79 raw generated sheets
these sprites were cut from: every pose on one image, never cut, never
scaled, never background-removed.

You do not need it to use this pack. Get it if you want to re-cut the art at
a different cell size, pick different poses, or do a cleaner cutout than
mine — the originals are 1024–2816 px wide and hold far more detail than the
finished strips, so starting there beats upscaling a strip.

It is on the same page, free, same CC0 license.

## `frames.json`

Every animation, with its cell size, frame count, suggested frame rate and
whether it should loop:

```json
"characters/char_01": [
  {"name": "idle", "strip": "idle.png", "frames": 5,
   "frame_width": 144, "frame_height": 112, "fps": 8.0, "loop": true,
   "frames_files": "frames/idle_00.png .. idle_04.png"}
]
```

Use nearest-neighbour filtering. The art is drawn at a high pixel density
so it stays sharp when scaled down; scaling *up* past 1× will look soft.

## License

**CC0 1.0 Universal** — public domain dedication. See `LICENSE.txt`.

Use it commercially, modify it, ship it, resell what you make with it.
No credit required. Credit is welcome but never expected.

## AI disclosure

**Every image in this pack was generated with Google Gemini from written
text prompts, then cut, cleaned, aligned and animated by hand.**

No existing artwork was used as an input, reference or img2img source at
any point in the process.
