# Backdrops

`grassland_day.webp` and `grassland_night.webp` (4096 x 4096) are Jon's detailed paintings
of the land. The farm sits on the bright spot in the middle, which has to stay there.
`scripts/ground.gd` draws them 34.5 cells wide, a bit wider than the largest farm, whatever
size the farm has. One takes about 64 MB of memory on the phone, so only the one that shows
is loaded, and both only at dawn and dusk. The clock of the phone decides which one shows, one
fades into the other, and `scripts/daylight.gd` colors the light in between.

`grass_detail.webp` is fine grass that repeats over them, for the closest zoom.

`yard_pete.webp`, `yard_plum.webp`, `yard_bristle.webp` and `yard_brack.webp` (1350 x 2400)
are Jon's pictures of the neighbors' farms, behind an invasion, and each has a `_wide` one
(2400 x 1350) for a phone on its side. The swamp and the wide ones are enlarged from 1344 x 756. `yard_home.webp` and
`yard_home_wide.webp` (2400 x 1350) are the player's own farm in a raid. The game puts
the player's barn into their middle.
