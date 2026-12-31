# Backdrops

`grass_day.webp` and `grass_night.webp` (2048 x 2048) are Jon's tiles of the land. They repeat
without a seam, and one covers 2048 world units, so one pixel is about one pixel of a phone at
the closest zoom. The clock of the phone decides which one shows, one fades into the other at
dawn and dusk, and `scripts/daylight.gd` colors the light in between.

A season can have its own pair, such as `grass_day_winter.webp` and `grass_night_winter.webp`,
in the same size. It shows once both are there. Spring and autumn have one. Until then the season has the usual grass.
The game draws snow patches in winter only as long as winter has no pair.

`yard_pete.webp`, `yard_plum.webp`, `yard_bristle.webp` and `yard_brack.webp` (1350 x 2400)
are Jon's pictures of the neighbors' farms, behind an invasion, and each has a `_wide` one
(2400 x 1350) for a phone on its side. The swamp and the wide ones are enlarged from 1344 x 756. `yard_home.webp` and
`yard_home_wide.webp` (2400 x 1350) are the player's own farm in a raid. The game puts
the player's barn into their middle.
