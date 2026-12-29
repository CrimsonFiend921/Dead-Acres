# Backdrops

`grassland_night.webp` (3072 x 3072) is Jon's grassland picture, made smaller
from 4096 x 4096 so it loads quickly on a phone. The farm sits on the bright spot
in the middle, which has to stay there. `scripts/ground.gd` draws it four times as
wide as the farm.

`grassland_day.webp` (2048 x 2048) is Jon's picture of the same land by day. The
clock of the phone decides which one shows, one fades into the other at dawn and
dusk, and `scripts/daylight.gd` colors the light in between.
