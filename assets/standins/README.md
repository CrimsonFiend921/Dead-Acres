# Stand-in art

Pictures Claude made because the asset pack has none, or has a damaged one. To
replace one, save the final picture under the same name with the same shape, or
larger with the same proportions. Then remove its line here.

| File | Size | Shows |
| --- | --- | --- |
| `../sprites/zombies/{sprig,rooty,cobb,beamer}_*.png` | About 260 x 240 | Poses made from one picture each. Good enough to keep |
| `../intro/backdrop_wide.png` | As it is | The title screen on its side |

Clothes drawn as full farmer pictures, one set for each outfit, would look
better than coloring. Draw them over the farmers in long johns, in the same 7 poses.

Drawn by code, so there is no file yet:

| Where | Size to make | Shows |
| --- | --- | --- |
| Mutated zombies, `scripts/farm_zombie.gd` | Like `../sprites/zombies/*.png` | Now each zombie is tinted and wears a hat of its crop, only the brain berry still sits on the head as it is |

The woman's `joy_1` is not used, because her fork changes hands.

The neighbors' bosses and some of the guards are the man and the woman in Closet clothes,
see `worn` in `scripts/rival.gd`. Their farms are painted, see `../backdrops/README.md`.
