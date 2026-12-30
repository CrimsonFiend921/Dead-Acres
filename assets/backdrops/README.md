# Backdrops

`grassland_night.webp` (3072 x 3072) is Jon's grassland picture, made smaller
from 4096 x 4096 so it loads quickly on a phone. The farm sits on the bright spot
in the middle, which has to stay there. `scripts/ground.gd` draws it 34.5
cells wide, a bit wider than the largest farm, whatever size the farm has.

`grassland_day.webp` (3072 x 3072) is Jon's picture of the same land by day, enlarged
from 2048 x 2048 with the fine grass of the night picture. The
clock of the phone decides which one shows, one fades into the other at dawn and
dusk, and `scripts/daylight.gd` colors the light in between.

`yard_pete.webp`, `yard_plum.webp` and `yard_bristle.webp` (1350 x 2400) are Jon's
pictures of the neighbors' farms, behind an invasion. `yard_home.webp` and
`yard_home_wide.webp` (2400 x 1350) are the player's own farm in a raid. The game puts
the player's barn into their middle. The neighbors' farms can get a `_wide` one too, for
a phone on its side. Until then `scripts/rival_yard.gd` draws a stand-in there.

`grass_detail.webp` is the fine grass of the day picture alone, as a tile without edges.
It lies over the backdrop on farms larger than 11 x 11, where the picture is stretched
so far that it blurs.
