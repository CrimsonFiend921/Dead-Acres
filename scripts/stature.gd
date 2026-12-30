class_name Stature
extends RefCounted
## How tall everyone is. The farmer is taller than any crop and about as tall as the
## barn door, and everyone else is measured against the farmer. The owner picked these sizes.

## The farmer on the farm, in world units.
const FARMER := 160.0
## In an invasion everyone is nearer to the player.
const FARMER_IN_BATTLE := 177.0
## No crop on a plot gets taller than this.
const CROP := 148.0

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
	"gray_cat": 0.47,
	"calico": 0.47,
	"black_cat": 0.47,
	"siamese": 0.47,
	"zombie_cat": 0.47,
	"ghost_cat": 0.47,
	"hound": 0.58,
	"bulldog": 0.5,
	"shepherd": 0.61,
	"husky": 0.58,
	"corgi": 0.48,
	"dalmatian": 0.56,
	"zombie_dog": 0.55,
	"ghost_dog": 0.55,
	"jay": 0.56,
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
	"jay": 258.0,
	"gray_cat": 302.0,
	"calico": 301.0,
	"black_cat": 300.0,
	"siamese": 310.0,
	"zombie_cat": 308.0,
	"ghost_cat": 302.0,
	"hound": 231.0,
	"bulldog": 235.0,
	"shepherd": 349.0,
	"husky": 324.0,
	"corgi": 323.0,
	"dalmatian": 305.0,
	"zombie_dog": 306.0,
	"ghost_dog": 315.0,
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
	return on_farm(character) * FARMER_IN_BATTLE / FARMER
