# Dead Acres — Game Design

**One-line pitch:** A cheerful farming sim where you plow, plant, and
harvest crops for gold, and plant corpses to grow an army of cute zombies,
then send them to invade the neighbors.

**IP note:** Inspired by the farming loop of Zombie Farm (The Playforge,
discontinued). All art, names, and zombie designs in Dead Acres are
original. Nothing from the original game is reused.

## Core loop

1. Plow plots, plant crops (carrots, pumpkins, corn). They grow in real
   time. Harvest for gold.
2. Plant corpses in special grave plots. Zombies grow over a longer timer.
   Harvest them into your army (cap it, e.g. 16).
3. Spend gold in the shop on seeds, fences, decorations, and new plot types.
4. Once you have enough zombies (e.g. 8+), invade a neighbor farm. Zombies
   shamble in one by one, the neighbor's farmhands fight back with
   pitchforks. Win and you loot gold and brains.
5. Level up to unlock new crops, zombie types, and decorations. Daily
   bonuses keep players coming back.

## Systems

- **Farm screen:** eight icons around the edges, each opening a menu that
  slides up from the bottom and stays hidden otherwise. Along the bottom, near
  the thumbs: Seeds, Building, Tools, Zombies, and Invasion. Near the top: Closet (the
  farmer's outfits), Zompedia, and Store. While the player places or removes
  something, Cancel and a confirm button take the icons' place.
- **Farm grid:** the farm is open grass on one isometric tile grid, and
  everything standing on it was placed by the player. Tapping empty grass
  previews a plot, which the player confirms or cancels. Plots have states
  (empty, plowed, planted, growing, ready) and stay in place after harvest.
  Anything placed can be removed again, after a confirmation.
- **Barn:** the player places one beginner barn (2 x 2 tiles), which stores up
  to 100 harvested crops. Ripe crops wait on their plot until there is a barn
  with room. Barn upgrades come later.
- **Building:** the Building menu holds everything the player can place: plots,
  the barn, houses, fences, plants, and decorations. Houses take 2 x 2 tiles and
  the rest one. Everything but plots and the barn can be flipped, and only looks
  good for now: no costs or bonuses yet.
- **Farm expansion:** the farm starts at 5 x 5 tiles and grows one column and
  one row at a time, up to 8 x 8. For now each step is earned by the total
  number of crops planted (16, 30, 45). Revisit once levels and gold exist.
- **Real-time growth timers** that keep ticking while the app is closed
  (save timestamps, compute on load). Until the crop table below is filled
  in, crops take 20 to 75 seconds.
- **Two currencies:** gold (earned) and brains (premium, earned from
  invasions and daily rewards).
- **Zombie types:** 10 to 15, each with a grow time, cost, and a combat
  stat. Mutations: planting a crop next to a corpse can produce a themed
  variant (e.g. tomato-headed zombie).
- **Invasion mode:** simple auto-battler. Zombies walk in, defenders throw
  things, tap a distracted zombie's thought bubble to refocus it. Win/lose
  by who is left standing.
- **Day/night cycle:** the farm darkens after 6pm local time, light again
  at 5am.
- **Save system:** local save file (JSON) with one backup, written shortly
  after every change and again on pause/quit.
- **Sound:** lighthearted music loop, plow/plant/harvest pops, zombie
  groans.

## Scope for version 1 (keep it shippable)

- Farm grid, 6 crops, 6 zombie types, shop, one invasion map, levels 1 to
  10, local save only.
- Cut for later: multiplayer, friends, leaderboards, in-app purchases,
  cloud save.

## Data tables to design

### Crops

| Crop | Seed cost | Grow time | Sell price | XP |
| ---- | --------: | --------: | ---------: | -: |
| Carrot | TBD | TBD | TBD | TBD |
| Pumpkin | TBD | TBD | TBD | TBD |
| Corn | TBD | TBD | TBD | TBD |
| (3 more) | TBD | TBD | TBD | TBD |

### Zombies

| Zombie | Corpse cost | Grow time | Health | Damage | Special ability |
| ------ | ----------: | --------: | -----: | -----: | --------------- |
| (6 types for v1) | TBD | TBD | TBD | TBD | TBD |

### Shop

Catalog and prices TBD: seeds, fences, decorations, plot upgrades.

### Levels

Level/XP curve for levels 1 to 10 TBD.

### Invasion maps

At least one neighbor farm with defender types and difficulty TBD.
