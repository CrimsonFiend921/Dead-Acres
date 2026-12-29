class_name PaidItems
extends RefCounted
## What will cost real money once payments are connected: special looks, brains
## and gold. Nothing here can be bought yet, and nothing in the game needs it.
## See docs/play-store.md for what has to happen before.

const LOOKS := "Looks"
const BRAINS := "Brains"
const GOLD := "Gold"
## `brains` and `gold` are what a pack holds.
const ALL: Dictionary[StringName, Dictionary] = {
	&"golden_farmer": {"tab": LOOKS, "title": "Gold outfit", "text": "Golden overalls and a golden hat for your farmer."},
	&"vampire_farmer": {"tab": LOOKS, "title": "Vampire outfit", "text": "A cape with a high collar, for farming at midnight."},
	&"ghost_carousel": {"tab": LOOKS, "title": "Ghost ride", "text": "A carousel for your farm, with ghosts to ride on."},
	&"flying_saucer": {"tab": LOOKS, "title": "Lost saucer", "text": "It crashed on your farm, and its lights still blink."},
	&"brains_small": {"tab": BRAINS, "title": "Jar of brains", "text": "10 brains.", "brains": 10},
	&"brains_medium": {"tab": BRAINS, "title": "Bucket of brains", "text": "30 brains.", "brains": 30},
	&"brains_large": {"tab": BRAINS, "title": "Cart of brains", "text": "80 brains.", "brains": 80},
	&"gold_small": {"tab": GOLD, "title": "Pouch of gold", "text": "2,000 gold.", "gold": 2000},
	&"gold_medium": {"tab": GOLD, "title": "Pot of gold", "text": "10,000 gold.", "gold": 10000},
	&"gold_large": {"tab": GOLD, "title": "Chest of gold", "text": "50,000 gold.", "gold": 50000},
}


## Whether Google Play can take payments. Until the owner's Play Console account
## is connected nothing is for sale, and the cards only say that it comes soon.
static func can_be_bought() -> bool:
	return false


static func picture(id: StringName) -> Texture2D:
	return Sprites.texture("paid/%s.png" % id)
