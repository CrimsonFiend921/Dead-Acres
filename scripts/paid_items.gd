class_name PaidItems
extends RefCounted
## What costs real money: packs of brains and gold, see Payments, and later special looks.
## Nothing in the game needs them. Google Play knows each pack by its id here, so an id
## must never change.

## Google forgets a purchase once it is handed over, so older tokens never come back.
const TOKENS_KEPT := 50
const LOOKS := "Looks"
const BRAINS := "Brains"
const GOLD := "Gold"
## `brains` is what a pack holds, and `crops` how many of the best crop its gold is worth, so
## that gold keeps its value as the farm grows. `dollars` is the price in the United States,
## for the owner to set in Play Console. The game shows the price that Google gives.
## The owner decided on these numbers. Brains must never make a one-tap button cheaper than
## its own price in Shortcuts.
const ALL: Dictionary[StringName, Dictionary] = {
	&"ghost_carousel": {"tab": LOOKS, "title": "Ghost ride", "text": "A carousel for your farm, with ghosts to ride on."},
	&"flying_saucer": {"tab": LOOKS, "title": "Lost saucer", "text": "It crashed on your farm, and its lights still blink."},
	&"brains_small": {"tab": BRAINS, "title": "Jar of brains", "brains": 30, "dollars": "$0.99"},
	&"brains_medium": {"tab": BRAINS, "title": "Bucket of brains", "brains": 180, "dollars": "$4.99"},
	&"brains_large": {"tab": BRAINS, "title": "Cart of brains", "brains": 400, "dollars": "$9.99"},
	&"gold_small": {"tab": GOLD, "title": "Pouch of gold", "crops": 150, "dollars": "$0.99"},
	&"gold_medium": {"tab": GOLD, "title": "Pot of gold", "crops": 550, "dollars": "$2.99"},
	&"gold_large": {"tab": GOLD, "title": "Chest of gold", "crops": 1100, "dollars": "$4.99"},
}

## Gold packs that were bought on this day. Each can be had once a day.
var _day := ""
var _bought: Array[StringName] = []
## The purchases that are in this farm already, by Google's token, the newest last.
var _received: Array[String] = []
## The gold a pack showed when the player went to pay for it. It never brings less.
var _promised: Dictionary[StringName, int] = {}


static func picture(id: StringName) -> Texture2D:
	return Sprites.texture("paid/%s.png" % id)


## The gold in a pack for the player's level right now, or 0.
static func gold_in(id: StringName) -> int:
	return Rewards.crops_worth(ALL[id].get("crops", 0))


## The amount in a pack, for its card.
static func holds(id: StringName) -> String:
	return "%d brains" % ALL[id]["brains"] if ALL[id].has("brains") else "%s gold" % HudStyle.number(gold_in(id))


static func text(id: StringName) -> String:
	var about := ALL[id]
	if about.has("brains"):
		return "%d brains." % about["brains"]
	if about.has("crops"):
		return "%s gold. The better your best crop, the more is in it." % HudStyle.number(gold_in(id))
	return about["text"]


## Turning the clock back doesn't bring a pack back.
func is_left(id: StringName) -> bool:
	return not ALL[id].has("crops") or DailyReward.today() > _day or id not in _bought


## Remembers a gold pack that the player just paid for.
func count_buy(id: StringName) -> void:
	if not ALL[id].has("crops"):
		return
	if DailyReward.today() > _day:
		_day = DailyReward.today()
		_bought.clear()
	_bought.append(id)


func promise(id: StringName) -> void:
	if ALL[id].has("crops"):
		_promised[id] = gold_in(id)


## The gold for a pack that was paid for. The farm may have grown since then, or started over.
func gold_for(id: StringName) -> int:
	return maxi(gold_in(id), _promised.get(id, 0))


func has_received(token: String) -> bool:
	return token in _received


func receive(token: String, id: StringName) -> void:
	_received.append(token)
	if _received.size() > TOKENS_KEPT:
		_received.pop_front()
	_promised.erase(id)
	count_buy(id)


func to_save() -> Dictionary:
	return {"gold_packs": {"day": _day, "bought": _bought, "promised": _promised}, "purchases": _received}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("gold_packs", {})
	_day = saved.get("day", "")
	_bought.clear()
	for id: String in saved.get("bought", []):
		if ALL.has(StringName(id)):
			_bought.append(StringName(id))
	_promised.clear()
	var promised: Dictionary = saved.get("promised", {})
	for id: String in promised:
		if ALL.has(StringName(id)):
			_promised[StringName(id)] = int(promised[id])
	_received.assign(data.get("purchases", []))
