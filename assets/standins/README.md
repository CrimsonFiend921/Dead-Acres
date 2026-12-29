# Stand-in art

Pictures Claude made because the asset pack has none, or has a damaged one. To
replace one, save the final picture under the same name with the same shape, or
larger with the same proportions. Then remove its line here.

| File | Size | Shows |
| --- | --- | --- |
| `hats/cap.svg`, `party.svg`, `pumpkin.svg`, `top_hat.svg`, `crown.svg` | 440 x 400 | A hat, with the brim where the head is in the file now |
| `hats/straw.png` | 440 x 410 | The straw hat of the first farmer, placed like the other hats |
| `../sprites/buildings/shop.png` | 440 x 470 | The shop building |
| `../sprites/boosters/*.png` | About 180 x 230 | The five boosters |
| `../sprites/paid/*.png` | About 230 x 240 | Looks, brains and gold in the Store that come later |
| `../sprites/crops/brain_berry_*.png` | About 280 x 280 | Four pictures of the brain berry, on the strawberry plant. The harvest is final |
| `../sprites/zombies/{sprig,rooty,cobb,beamer}_*.png` | About 260 x 240 | Poses made from one picture each. Good enough to keep |
| `../sprites/decorations/{prize_pumpkin,lucky_coin,frog_pond,moon_lamp,victory_flag,parcel_pile}.png` | About 330 x 330 | Prizes of the weekly events |
| `../intro/backdrop_wide.png` | As it is | The title screen on its side |
| `clothes/shirt.svg`, `overalls.svg`, `fork.svg` | 320 x 320 | Closet cards, in white and grey. The game colors them |

Clothes drawn as full farmer pictures, one set for each outfit, would look
better than coloring. Draw them over the farmers in long johns, in the same 7 poses.

Drawn by code, so there is no file yet:

| Where | Size to make | Shows |
| --- | --- | --- |
| `scripts/rival_yard.gd` | 2160 x 4800, ground from 36% down | The neighbor's farm behind an invasion, with clear grass in the middle for the fight |
| Mutated zombies, `scripts/farm_zombie.gd` | Like `../sprites/zombies/*.png` | Now each zombie is tinted and wears the crop on its head |

The farmer's `dig`, `plant` and `joy` pictures were only drawn dressed. Their
`johns` and `bib` layers in `../sprites/farmer/layers/` are those clothes in cream,
and the bare heads wear the hair of the standing farmer, until there are pictures in
long johns like for the other seven poses. The woman's `joy_1` is not used, because
her fork changes hands.

The neighbors' farmhands and bosses are the man and the woman in Closet clothes,
see `worn` in `scripts/rival.gd`. Their yards are drawn by `scripts/rival_yard.gd`.
