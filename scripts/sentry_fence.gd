class_name SentryFence
extends Workshop
## A fence with lanterns that keeps nosy neighbors off the farm. One turns up every
## few hours, runs from it, and drops some gold that waits for the player. Nothing
## happens to a farm without one.

const ID := &"sentry_fence"
## By its level.
const WATCH_SECONDS: Array[float] = [8 * 3600.0, 6 * 3600.0, 6 * 3600.0]
## A visitor drops as much gold as this many of the player's best crop are worth, by level.
const CROPS: Array[int] = [8, 12, 24]
## Every so many visitors, one drops a brain too.
const BRAIN_EVERY := 5
const GOLD := &"gold"


func _init(covered: Rect2i, is_flipped: bool) -> void:
	super(ID, covered, is_flipped)
	_shows_time = false
	_bubble_center = Vector2(0, -290)
	making = GOLD
	started_at = Time.get_unix_time_from_system()
	ready_at = started_at + WATCH_SECONDS[level]


func product_title() -> String:
	return "Gold"


func product_picture() -> Texture2D:
	return preload("res://assets/sprites/ui/gold_coin.png")


## Takes what the visitor dropped, and waits for the next one.
func collect() -> void:
	take_out()
	wait_again()


## A visitor only runs from one fence, so the others wait for the next one too.
func wait_again() -> void:
	_start(GOLD, WATCH_SECONDS[level])


func hurry() -> void:
	ready_at = minf(ready_at, Time.get_unix_time_from_system() + WATCH_SECONDS[level])


func to_save() -> Dictionary:
	return {"started_at": started_at, "ready_at": ready_at}


func restore(saved: Dictionary) -> void:
	if saved.has("ready_at"):
		_go_on(GOLD, saved, WATCH_SECONDS[level])
