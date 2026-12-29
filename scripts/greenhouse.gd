class_name Greenhouse
extends Workshop
## A greenhouse on the farm. The crops of all four seasons grow in it all year,
## a whole seed pack at a time.

const ID := &"greenhouse"
const GROW_SECONDS := 30 * 60.0
const BATCH := Prices.SEED_PACK

## Crops that are still in there. A full barn leaves some for later.
var amount := 0


func _init(covered: Rect2i, is_flipped: bool) -> void:
	super(ID, covered, is_flipped)
	# Like on the plots, the time of a crop only comes up on a tap.
	_shows_time = false
	_bubble_center = Vector2(0, -250)


func product_title() -> String:
	return Farm.CROPS[making]


func product_picture() -> Texture2D:
	return picture_of(making)


static func picture_of(crop_id: StringName) -> Texture2D:
	return Sprites.crop_stages(crop_id)[Plot.Stage.HARVESTED]


## Whether the player has the seeds for a batch, or the gold to buy them.
static func can_grow(crop_id: StringName, inventory: Inventory) -> bool:
	return inventory.amount(crop_id) >= BATCH or inventory.can_buy(crop_id)


func grow(crop_id: StringName) -> void:
	amount = BATCH
	_start(crop_id, GROW_SECONDS)


func to_save() -> Dictionary:
	return {"crop": making, "amount": amount, "started_at": started_at, "ready_at": ready_at}


func restore(saved: Dictionary) -> void:
	var crop_id := StringName(saved.get("crop", ""))
	if crop_id in Seasons.CROPS.values():
		amount = clampi(int(saved.get("amount", BATCH)), 1, BATCH)
		_go_on(crop_id, saved, GROW_SECONDS)
