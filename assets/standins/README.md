# Stand-in art

Pictures Claude made because the asset pack has none, or has a damaged one. To
replace one, save the final picture under the same name with the same shape, or
larger with the same proportions. Then remove its line here.

| File | Size | Shows |
| --- | --- | --- |
| `fence_corner_back.png` | 400 x 280 | Fence corner at the back of the farm: rails run down to the left and right |
| `fence_corner_side.png` | 400 x 349 | Fence corner at the left of the farm: rails run up and down to the right. The game mirrors it for the right side |
| `barn_big.png` | 287 x 258 | Second barn, same shape as `buildings/barn.png`, blue with a wooden roof |
| `barn_grand.png` | 287 x 258 | Third barn, same shape, purple with a golden roof |
| `order_board.svg` | 320 x 330 | Wooden notice board with paper notes, where neighbors ask for crops |
| `hats/{chef,cowboy,flowers,hearts,bunny,sunny,witch,cozy}.svg` | 440 x 400 | Hats, placed like the other hats |
| `holidays/*.svg` (5) | about 230 x 200 to 330 | Balloon bunch, egg nest, campfire, jack-o'-lantern, lit tree |
| `fence_gate.png` | 330 x 418 | Closed gate that follows the grid, up to the right |
| `icon_edit.svg` | 180 x 180 | The pencil button that edits the farm, like `../sprites/menus/icon_settings.png` |
| `farmer/{man,woman}_head_*.png` (14) | Same as each `../sprites/farmer/{man,woman}_*.png` | The farmer with a bare head, for wearing the Closet's hats. The hair on top is painted by a script |
| `farmer/{man,woman}_{shirt,overalls,tool}_*.png` (42) | Same as each farmer picture | Only the shirt, the overalls or the fork's metal, in light grey on the same spot. The game colors them |
| `hats/cap.svg`, `party.svg`, `pumpkin.svg`, `top_hat.svg`, `crown.svg` | 440 x 400 | A hat, with the brim where the head is in the file now |
| `hats/straw.png` | 440 x 410 | The straw hat of the first farmer, placed like the other hats |
| `hats/farm_cap.png` | 224 x 110 | The farmer's own cap, for its card in the Closet |
| `clothes/shirt.svg`, `overalls.svg`, `fork.svg` | 320 x 320 | Closet cards, in white and grey. The game colors them |

Clothes drawn as full farmer pictures, one set for each outfit, would look
better than coloring. That needs 7 pictures for each outfit and person.

Drawn by code, so there is no file yet:

| Where | Size to make | Shows |
| --- | --- | --- |
| `scripts/rival_yard.gd` | 2160 x 4800, ground from 36% down | The neighbor's farm behind an invasion, with clear grass in the middle for the fight |
| Mutated zombies, `scripts/farm_zombie.gd` | Like `../sprites/zombies/*.png` | Now each zombie is tinted and wears the crop on its head |

Planting and celebrating have no pictures of their own yet: the farmer works with
the two jab pictures, and hops with the idle one.

The bigger barns, the clothes and the bare heads are made from the final pictures
in `../sprites/`. When one of those changes, make these again.

The neighbors' farmhands and bosses are the man and the woman in Closet clothes,
see `worn` in `scripts/rival.gd`. Their yards are drawn by `scripts/rival_yard.gd`.
