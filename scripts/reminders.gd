class_name Reminders
extends RefCounted
## Notifications on the phone when something on the farm is done while the game
## is closed. Android shows them, see addons/reminders. Nothing happens elsewhere.

const JAVA_CLASS := "com.crimsonfiend.deadacres.reminders.Reminder"
const PERMISSION := "android.permission.POST_NOTIFICATIONS"
## Never more than this many at a time.
const MOST := 5
## Whatever is done sooner than this needs no reminder.
const SOONEST := 5 * 60
## Nothing buzzes at night. What gets done then is told in the morning.
const QUIET_FROM := 22
const QUIET_TO := 8


## Asks the player's permission, which Android 13 and later want.
static func ask_permission() -> void:
	if OS.get_name() == "Android":
		OS.request_permission(PERMISSION)


## Makes the list of reminders. Each time is in seconds from now, and 0 if there
## is nothing to tell. Returns "title", "text" and "in" for each.
static func plan(crops: int, zombies: int, dishes: int, energy: int, clock_seconds: int, errands := 0) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for about: Array in [
		[crops, "Your crops are ripe!", "Funny faces are waiting to be harvested."],
		[zombies, "Something is moving in the graves...", "A new zombie is ready to rise."],
		[dishes, "Mmm, that smells good!", "Your kitchen is done cooking."],
		[energy, "Your zombies are rested", "They have full energy for an invasion."],
		[errands, "Someone is back from an errand", "What is in the bag?"],
	]:
		if about[0] >= SOONEST:
			list.append({"title": about[1], "text": about[2], "in": wait_for_day(about[0], clock_seconds)})
	return list


## `clock_seconds` is the time of day now, in seconds after midnight.
static func wait_for_day(seconds: int, clock_seconds: int) -> int:
	var then := (clock_seconds + seconds) % 86400
	if then >= QUIET_FROM * 3600:
		return seconds + 86400 - then + QUIET_TO * 3600
	if then < QUIET_TO * 3600:
		return seconds + QUIET_TO * 3600 - then
	return seconds


static func schedule(list: Array[Dictionary]) -> void:
	var java := _java()
	if java == null:
		return
	for number in mini(list.size(), MOST):
		java.schedule(context(), number, list[number]["in"], 
			TranslationServer.translate(list[number]["title"]), TranslationServer.translate(list[number]["text"]))


## The player is back, so there is nothing left to tell.
static func cancel() -> void:
	var java := _java()
	if java:
		java.cancelAll(context(), MOST)


static func _java() -> Object:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return null
	return JavaClassWrapper.wrap(JAVA_CLASS)


static func context() -> Object:
	return Engine.get_singleton("AndroidRuntime").getApplicationContext()
