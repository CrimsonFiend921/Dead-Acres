# Backdrops

`grass_day.webp` and `grass_night.webp` (2048 x 2048) are the ground of the farm. Each holds
two by two tiles like a checkerboard, repeats without a seam, and covers 2048 world units, so
one pixel is about one pixel of a phone at the closest zoom. For now they are cut from Jon's
first two grassland paintings; new square pictures by Jon replace them, with `make.py` in the
art folder. The clock of the phone decides which one shows, one fades into the other at dawn
and dusk, and `scripts/daylight.gd` colors the light in between.

`yard_pete.webp`, `yard_plum.webp`, `yard_bristle.webp` and `yard_brack.webp` (1350 x 2400)
are Jon's pictures of the neighbors' farms, behind an invasion, and each has a `_wide` one
(2400 x 1350) for a phone on its side. The swamp and the wide ones are enlarged from 1344 x 756. `yard_home.webp` and
`yard_home_wide.webp` (2400 x 1350) are the player's own farm in a raid. The game puts
the player's barn into their middle.
