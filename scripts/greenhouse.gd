class_name Greenhouse
extends Workshop
## A greenhouse on the farm. The crops of all four seasons grow in it all year,
## one or more whole seed packs at a time.

const ID := &"greenhouse"
## By its level.
const GROW_SECONDS: Array[float] = [30 * 60.0, 30 * 60.0, 20 * 60.0]
## How many crops it grows at once, by its level.
const BATCHES: Array[int] = [Prices.SEED_PACK, 2 * Prices.SEED_PACK, 4 * Prices.SEED_PACK]

## Crops that are still in there. A full barn leaves some for later.
var amount := 0


func _init(covered: Rect2i, is_flipped: bool) -> void:
	super(ID, covered, is_flipped)
	# Like on the plots, the time of a crop only comes up on a tap.
	_shows_time = false
	_bubble_center = Vector2(0, -376)


func product_title() -> String:
	return Farm.CROPS[making]


func product_picture() -> Texture2D:
	return picture_of(making)


static func picture_of(crop_id: StringName) -> Texture2D:
	return Sprites.crop(crop_id)


## Whether the player has the seeds for a batch, or the gold to buy them.
func can_grow(crop_id: StringName, inventory: Inventory) -> bool:
	return inventory.amount(crop_id) >= batch() or inventory.can_buy(crop_id, packs())


func batch() -> int:
	return BATCHES[level]


func packs() -> int:
	return batch() / Prices.SEED_PACK


func grow(crop_id: StringName) -> void:
	amount = batch()
	_start(crop_id, GROW_SECONDS[level])


func to_save() -> Dictionary:
	return {"crop": making, "amount": amount, "started_at": started_at, "ready_at": ready_at}


func restore(saved: Dictionary) -> void:
	var crop_id := StringName(saved.get("crop", ""))
	if crop_id in Seasons.CROPS.values():
		amount = clampi(int(saved.get("amount", BATCHES[0])), 1, BATCHES[-1])
		_go_on(crop_id, saved, GROW_SECONDS[0])
