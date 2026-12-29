# Stand-in art

Pictures Claude made because the asset pack has none, or has a damaged one. To
replace one, save the final picture under the same name with the same shape, or
larger with the same proportions. Then remove its line here.

| File | Size | Shows |
| --- | --- | --- |
| `order_board.svg` | 320 x 330 | Wooden notice board with paper notes, where neighbors ask for crops |
| `farmhand_seed.svg` | 300 x 320 | The seed of the zombie farmhand, with a small cap and one eye |
| `icon_edit.svg` | 180 x 180 | The pencil button that edits the farm, like `../sprites/menus/icon_settings.png` |
| `hats/cap.svg`, `party.svg`, `pumpkin.svg`, `top_hat.svg`, `crown.svg` | 440 x 400 | A hat, with the brim where the head is in the file now |
| `hats/straw.png` | 440 x 410 | The straw hat of the first farmer, placed like the other hats |
| `clothes/shirt.svg`, `overalls.svg`, `fork.svg` | 320 x 320 | Closet cards, in white and grey. The game colors them |

Clothes drawn as full farmer pictures, one set for each outfit, would look
better than coloring. Draw them over the farmers in long johns, in the same 7 poses.

Drawn by code, so there is no file yet:

| Where | Size to make | Shows |
| --- | --- | --- |
| `scripts/rival_yard.gd` | 2160 x 4800, ground from 36% down | The neighbor's farm behind an invasion, with clear grass in the middle for the fight |
| Mutated zombies, `scripts/farm_zombie.gd` | Like `../sprites/zombies/*.png` | Now each zombie is tinted and wears the crop on its head |

Planting and celebrating have no pictures of their own yet: the farmer works with
the two jab pictures, and hops with the idle one.

The zombie farmhand's `grave`, `emerge_1`, `emerge_2` and `portrait_farmhand` in
`../sprites/zombies/` are put together from finished pictures, and the skin of his
two attack pictures is recolored.

The neighbors' farmhands and bosses are the man and the woman in Closet clothes,
see `worn` in `scripts/rival.gd`. Their yards are drawn by `scripts/rival_yard.gd`.
