# Menu icons

Jon's icons for the farm screen, cut out of their backgrounds. The titles are
part of the pictures, so the game adds no labels.

Each file is 392 x 424 pixels, twice its size on screen, with the picture at
the bottom center. To replace one, keep that size and the file name. The game
draws the chosen crop on the front of the blank bag in `seeds.png`, at
`BAG_FRONT` in `scripts/menu_icons.gd`.

`tutorial_hand.png` (214 x 480) points at what to tap in the tutorial. Its
fingertip is at `FINGERTIP` in `scripts/pointer.gd`.

`menu.png` (368 x 331) is the button of three planks that opens the menu.

`goals.png` is a stand-in made by Claude: a trophy over a banner that says Goals.

`energy.svg` is a stand-in for the bolt on the energy bar. The bars themselves
are drawn in `scripts/stat_bar.gd`, because the ones in the asset pack have
their fill and numbers painted in.
