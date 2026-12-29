# Menu icons

Jon's icons for the farm screen, cut out of their backgrounds. The titles are
part of the pictures, so the game adds no labels.

Each file is 392 x 424 pixels, twice its size on screen, with the picture at
the bottom center. To replace one, keep that size and the file name. The game
draws the chosen crop on the front of the blank bag in `seeds.png`, at
`BAG_FRONT` in `scripts/menu_icons.gd`.

Six of them were drawn much darker. Their insides have been brightened by a script,
and the outlines kept.

`tutorial_hand.png` (214 x 480) points at what to tap in the tutorial. Its
fingertip is at `FINGERTIP` in `scripts/pointer.gd`.

`menu.png` (368 x 331) is the button of three planks that opens the menu.

`energy.png` is the bolt on the energy bar and over charged zombies, and
`camera.png` the button for a farm photo.

The frames, coin, brain, star, clock and round signs of the farm screen are in
`../sprites/hud/`. The frames have no picture in them and are drawn at any length by
`scripts/wood_frame.gd`.
