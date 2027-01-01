class_name Photos
extends RefCounted
## Pictures of the farm. On Android they go to the gallery and can be sent on, see
## addons/reminders. Elsewhere they are saved with the game.

const JAVA_CLASS := "com.crimsonfiend.deadacres.photos.Photo"
const FILE := "user://farm_photo.png"

## Where the last picture is in the gallery, or empty.
static var _address := ""


## Returns false if the phone couldn't keep it.
static func save(picture: Image) -> bool:
	_address = ""
	if picture == null or picture.save_png(FILE) != OK:
		return false
	var java := _java()
	if java == null:
		return OS.get_name() != "Android"
	_address = str(java.save(Reminders.context(), ProjectSettings.globalize_path(FILE),
		"Dead Acres %s.png" % Time.get_datetime_string_from_system().replace(":", "-")))
	return not _address.is_empty()


static func can_share() -> bool:
	return not _address.is_empty()


static func share() -> void:
	if can_share():
		_java().share(Reminders.context(), _address, TranslationServer.translate("Share your farm"))


static func _java() -> Object:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return null
	return JavaClassWrapper.wrap(JAVA_CLASS)
