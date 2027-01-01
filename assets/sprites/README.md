# Dead Acres Asset Pack

Art for the Dead Acres zombie farming game, cut from Jon's Gemini sprite
sheets into individual transparent PNG frames Claude can animate in Godot.

## What's in here

| Folder | Contents |
| --- | --- |
| `farmer/` | Zombie farmer (idle, walk, planting, celebrating), farmhand defender (idle, jab, walk), farm dog (bark, run), shopkeeper portrait |
| `zombies/` | 7 zombie types, each with grave, emerge 1-2, idle, walk 1-4, attack 1-2, plus a UI portrait badge: Shambo, Drizzle, Pip, Mort, Brutus, Farmhand, Sprig |
| `crops/` | 6 crops x 5 growth stages (seed packet, sprout, mid, mature, harvested): carrot, pumpkin, corn, tomato, potato, sunflower |
| `graves/` | A clawing hand for each of the 19 crops, for a ripe grave whose zombie the crop changed. All zombies share them, the soil is 280 wide and ends 6 above the lower edge |
| `terrain/` | Grass tile, dirt plots (empty, sprouting, harvest ready), grave plots (fresh, spooky), dirt path, pond tile |
| `buildings/` | Barn, farmhouse, silo, well, scarecrow |
| `decorations/` | Fences (straight, corner, gate), oak tree, dead spooky tree, flower patches, rock, bush, hay bale, wooden sign |
| `ui/` | Gold coin, brain icon, XP star, heart, buttons (idle, hover, disabled), parchment panel, clock, thought bubble, gift box, lock, arrow, close, check |
| `effects/` | Level-up burst, harvest sparkle, rise poof, hit stars, coin pop, dirt particles, moon/stars, confetti |
| `menus/` | Full mobile UI kit: shop panel, goals panel, level-up panel, BUY / CLAIM / UPGRADE buttons, PLAY normal + pressed, LOCKED, round icon buttons (settings, music, pause, sound, home), coin + brain counters, XP star badge, HP heart, timer clock, thought bubble, daily reward gift box, lock icons, arrows, close/check, level-up starburst, success burst, progress bar, energy bar |

## How to use it in Godot

1. Copy the folders into the project, e.g. `assets/sprites/`.
2. Read `manifest.json`. It lists every sprite with its pixel size, the
   animation frame lists with suggested FPS and loop flags, and the crop
   growth-stage order.
3. Frames are individual PNGs of varying sizes, not a uniform grid. Build
   `AnimatedSprite2D` `SpriteFrames` from the individual files named in
   `manifest.json` under `animations`. Do not try to slice a sheet, the
   sheets are already cut.
4. Suggested FPS is in the manifest. Walk cycles are 4 frames, zombie
   emerge is 2 frames played once, attacks are 2 frames played once.
5. Crop stages are not animations. A plot shows one stage sprite at a time:
   `seed_packet` -> `sprout` -> `mid` -> `mature` -> `harvested`.
6. Zombie portraits are UI badges with the name plate baked in. Use them
   in the shop, the army list, and the invasion picker.
7. Menu panels are full images. Use as-is for the first pass, or slice
   into a 9-patch later if the panel needs to stretch.

## Notes

- All art is Jon's own Gemini generations, made as original art for this
  game. The Zombie Farm / Zombie Farm 2 images in `references/` are style
  reference only, never used as game assets, and none of their art is in
  this pack.
- Crops never wither. Plot states are empty, plowed, planted, growing,
  ready only.
- The farmer in this pack is the classic straw-hat look. Farmer
  customization (swappable hats, shirts, overalls, tools) is a planned
  feature, not decided yet. Do not build a customization screen until Jon
  picks the options.
- Zombie names in this pack are the Gemini sheet's working names (Shambo,
  Drizzle, Pip, Mort, Brutus, Farmhand, Sprig). They are suggestions, not locked.
