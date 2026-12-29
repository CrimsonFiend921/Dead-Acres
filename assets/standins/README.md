# Stand-in art

Pictures Claude made because the asset pack has none, or has a damaged one. To
replace one, save the final picture under the same name with the same shape, or
larger with the same proportions. Then remove its line here.

| File | Size | Shows |
| --- | --- | --- |
| `fence_corner_back.png` | 400 x 280 | Fence corner at the back of the farm: rails run down to the left and right |
| `fence_corner_side.png` | 400 x 349 | Fence corner at the left of the farm: rails run up and down to the right. The game mirrors it for the right side |
| `barn_big.png` | 304 x 266 | Second barn, same shape as `buildings/barn.png`, blue with a wooden roof |
| `barn_grand.png` | 304 x 266 | Third barn, same shape, purple with a golden roof |
| `order_board.svg` | 320 x 330 | Wooden notice board with paper notes, where neighbors ask for crops |
| `kitchen.svg` | 330 x 350 | Outdoor kitchen: a stone oven with a chimney, a fire and a cauldron of green soup |
| `dishes/*.svg` (7) | 200 x 200 | Carrot juice, sunflower bread, popcorn, tomato soup, potato pie, graveyard stew, pumpkin pie, each with a funny face |
| `weather/*.svg` (3) | 160 x 160 | Round signs with a small cloud with eyes: rain, snow and fog |
| `crops/*.svg` (20) | packet 81 x 95, on the plot 104 x 98 to 116 x 112, harvested 100 x 100 | Strawberry, melon, grapes and frost cabbage, five pictures each like the crops of the asset pack |
| `hats/{chef,cowboy,flowers,hearts,bunny,sunny,witch,cozy}.svg` | 440 x 400 | Hats, placed like the other hats |
| `holidays/*.svg` (5) | about 230 x 200 to 330 | Balloon bunch, egg nest, campfire, jack-o'-lantern, lit tree |
| `fence_gate.png` | 330 x 418 | Closed gate that follows the grid, up to the right |
| `farmer/nohat_*.png` (7) | Same as each `../sprites/farmer/farmer_*.png` | The farmer without a hat, for wearing the Closet's hats: idle 1 and 2, walk 1 to 4, planting |
| `farmer/shirt_*.png` (8) | Same as each farmer picture | Only the shirt, in light grey, on the same spot. The game colors it |
| `farmer/overalls_*.png` (8) | Same as each farmer picture | Only the overalls, in light grey |
| `farmer/tool_idle_1.png`, `farmer/tool_planting.png` | Same as each farmer picture | Only the metal of the tool, in light grey |
| `hats/cap.svg`, `party.svg`, `pumpkin.svg`, `top_hat.svg`, `crown.svg` | 440 x 400 | A hat, with the brim where the head is in the file now |
| `hats/straw.png` | 94 x 59 | The farmer's own straw hat, for its card in the Closet |
| `clothes/shirt.svg`, `overalls.svg`, `hoe.svg` | 320 x 320 | Closet cards, in white and grey. The game colors them |

Clothes drawn as full farmer pictures, one set for each outfit, would look
better than coloring. That needs 8 pictures for each outfit.

Drawn by code, so there is no file yet:

| Where | Size to make | Shows |
| --- | --- | --- |
| `scripts/rival_yard.gd` | 2160 x 4800, ground from 36% down | The neighbor's farm behind an invasion, with clear grass in the middle for the fight |
| Farmhand who throws, `scripts/fighter.gd` | Like `../sprites/farmer/farmhand_*.png` | A farmhand with a basket of tomatoes: idle, 4 walk frames, 2 throwing frames. Now the same farmhand, tinted |
| Mutated zombies, `scripts/farm_zombie.gd` | Like `../sprites/zombies/*.png` | Now each zombie is tinted and wears the crop on its head |

Repaired pictures in the asset pack, which also need final art:

| File | Size | Shows |
| --- | --- | --- |
| `../sprites/crops/pumpkin_seed_packet.png` | 81 x 95 | Paper seed bag with a pumpkin on it |
| `../sprites/crops/corn_seed_packet.png` | 81 x 95 | Paper seed bag with corn on it |
| `../sprites/crops/sunflower_mature.png` | 78 x 126 | Grown sunflower with a zombie face, on its soil |

Bosses in invasions (Grandpa Plum, Baron Bristle) are the farmhand's pictures,
larger, in another color and with a closet hat. Their yards are drawn by
`scripts/rival_yard.gd`.
