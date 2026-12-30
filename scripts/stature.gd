class_name Stature
extends RefCounted
## How tall everyone is. The farmer is measured against the barn door, and
## everyone else against the farmer.

## The farmer on the farm, in world units: just under the beam of the barn door.
const FARMER := 118.0
## In an invasion everyone is nearer to the player, by the same amount.
const IN_BATTLE := 1.5

## Next to the farmer. A drawing stands upright, from the feet to the top of the head.
const HEIGHTS: Dictionary[String, float] = {
	"man": 1.0,
	"woman": 1.0,
	"guard": 1.08,  # With the bucket on the head.
	"thrower": 1.08,  # With the colander.
	"plum": 1.0,
	"brack": 1.0,
	"bristle": 1.05,  # With the top hat.
	"dog": 0.55,  # Sitting, like all pets.
	"tabby": 0.47,
	"farmhand": 1.0,
	"tommy": 0.98,
	"shambo": 0.95,
	"punkin": 0.98,
	"corny": 1.02,
	"shroomy": 0.94,
	"brutus": 1.2,
	"rooty": 0.84,
	"cobb": 0.88,
	"beamer": 0.88,
	"sprig": 0.78,
	"wisp": 0.86,
}
## The owner of a farm stands out from the guards.
const BOSS := 1.35

## Pixels from the feet to the top of the head in the resting pose.
const DRAWN: Dictionary[String, float] = {
	"man": 312.0,
	"woman": 311.0,
	"guard": 335.0,
	"thrower": 335.0,
	"plum": 320.0,
	"brack": 329.0,
	"bristle": 333.0,
	"dog": 242.0,
	"tabby": 278.0,
	"farmhand": 198.0,
	"tommy": 186.0,
	"shambo": 178.0,
	"punkin": 188.0,
	"corny": 189.0,
	"shroomy": 176.0,
	"brutus": 198.0,
	"rooty": 166.0,
	"cobb": 172.0,
	"beamer": 173.0,
	"sprig": 150.0,
	"wisp": 173.0,
}


## The scale that gives a character its height on the farm.
static func on_farm(character: String) -> float:
	return FARMER * HEIGHTS[character] / DRAWN[character]


static func in_battle(character: String) -> float:
	return on_farm(character) * IN_BATTLE
