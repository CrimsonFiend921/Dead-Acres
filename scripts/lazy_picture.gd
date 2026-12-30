class_name LazyPicture
extends TextureRect
## A picture in a menu. It can wait until it comes into view, so a menu nobody opens
## takes no time when the farm loads, and no memory.

## Gives the picture, or is empty once it did.
var _look_up := Callable()


## `picture` is a Texture2D, or a Callable that gives one later.
func _init(picture: Variant) -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = MOUSE_FILTER_IGNORE
	show_picture(picture)


func show_picture(picture: Variant) -> void:
	_look_up = picture if picture is Callable else Callable()
	if picture is Texture2D:
		texture = picture
	elif is_inside_tree():
		_notification(NOTIFICATION_VISIBILITY_CHANGED)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_VISIBILITY_CHANGED, NOTIFICATION_ENTER_TREE] and _look_up.is_valid() and is_visible_in_tree():
		texture = _look_up.call()
		_look_up = Callable()
