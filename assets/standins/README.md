# Stand-in art

Pictures Claude made because the asset pack has none, or has a damaged one. To
replace one, save the final picture under the same name with the same shape, or
larger with the same proportions. Then remove its line here.

| File | Size | Shows |
| --- | --- | --- |
| `hats/cap.svg`, `party.svg`, `pumpkin.svg`, `top_hat.svg`, `crown.svg` | 440 x 400 | A hat, with the brim where the head is in the file now |
| `hats/straw.png` | 440 x 410 | The straw hat of the first farmer, placed like the other hats |
| `../sprites/crops/brain_berry_*.png` | About 280 x 280 | Four pictures of the brain berry, on the strawberry plant. The harvest is final |
| `../sprites/crops/{beet,ghost_pepper}_*.png` | Like `garlic_*` and `chili_*` | Garlic and chili in other colors |
| `../sprites/dishes/{beet_burger,ghost_curry}.png` | 256 x 256 | The bread with beet slices, and the chili bowl in pale blue |
| `../sprites/decorations/garden_gnome.png` | About 210 x 330 | The garden gnome that zombies find on errands |
| `../sprites/effects/barrel_lid.png` | About 180 x 200 | The shield of Captain Brack's guards |
| `../sprites/zombies/{sprig,rooty,cobb,beamer}_*.png` | About 260 x 240 | Poses made from one picture each. Good enough to keep |
| `../icons/upgrade.png` | 256 x 256 | The Upgrade button: the game's own piece of land with a green arrow |
| `../sprites/hud/upgrade_{boots,gloves,rake,tank,graves}.png` | 240 x 240 | Upgrades of the farmer and the zombies in the Upgrade menu |
| `../sprites/terrain/{rich,golden}_plot_{dry,empty,wet}.png` | 283 x 147, or larger like all `dirt_plot_*.png` | Rich and golden soil before plowing, plowed and watered: the first soil in other colors |
| `../sprites/buildings/{well,kitchen,greenhouse,sentry_fence}_{2,3}.png` | Like the first picture of each, or larger | The upgraded buildings: the first picture with blue or gold paint and a sign with stars. The game shows them as wide as the first one |
| `../intro/backdrop_wide.png` | As it is | The title screen on its side |
| `clothes/shirt.svg`, `overalls.svg`, `fork.svg` | 320 x 320 | Closet cards, in white and grey. The game colors them |

Clothes drawn as full farmer pictures, one set for each outfit, would look
better than coloring. Draw them over the farmers in long johns, in the same 7 poses.

Drawn by code, so there is no file yet:

| Where | Size to make | Shows |
| --- | --- | --- |
| `scripts/rival_yard.gd` | 2400 x 1350, see `../backdrops/README.md` | The three neighbors' farms for a phone on its side |
| `scripts/rival_yard.gd` | 2160 x 4800 and 2400 x 1350 | Captain Brack's swamp, `yard_brack.webp` and `yard_brack_wide.webp` |
| Mutated zombies, `scripts/farm_zombie.gd` | Like `../sprites/zombies/*.png` | Now each zombie is tinted and wears the crop on its head |
| `../sprites/zombies/wisp_*.png`, `portrait_wisp.png` | About 260 x 240 | Wisp, poses made from one drawing |
| `../sprites/buildings/zombie_hotel.png` | 640 x 776 | Zombie hotel on 3 x 3 fields |

The woman's `joy_1` is not used, because her fork changes hands.

The neighbors' farmhands and bosses are the man and the woman in Closet clothes,
see `worn` in `scripts/rival.gd`. Their farms are painted, see `../backdrops/README.md`.
