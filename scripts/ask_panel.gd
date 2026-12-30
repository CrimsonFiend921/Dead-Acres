class_name AskPanel
extends Dialog
## A picture and a few words, with one thing to do about it or nothing at all.

const TEXT_WIDTH := 760.0
const PICTURE_HEIGHT := 230.0
const SCENE_HEIGHT := 440.0

var _picture := HudStyle.picture(null, Vector2(TEXT_WIDTH, PICTURE_HEIGHT))
var _text := HudStyle.paragraph("", 38, TEXT_WIDTH)
var _action := HudStyle.button("", Vector2(TEXT_WIDTH, 108), 40)
var _then := Callable()


func _init() -> void:
	super("", "Close", &"small")
	rows.add_child(_picture)
	rows.add_child(_text)
	rows.add_child(_action)
	_action.pressed.connect(func() -> void:
		var then := _then
		dismiss()
		then.call())


func tell(title: String, picture: Texture2D, text: String) -> void:
	ask(title, picture, text, "", Callable())


## `then` runs when the player presses the button that says `action`.
func ask(title: String, picture: Texture2D, text: String, action: String, then: Callable,
		enabled := true, color := HudStyle.GO) -> void:
	set_title(title)
	_picture.texture = picture
	_picture.visible = picture != null
	_picture.modulate = Color.WHITE
	_picture.custom_minimum_size.y = PICTURE_HEIGHT
	_text.text = text
	_action.visible = not action.is_empty()
	_action.text = action
	_action.disabled = not enabled
	HudStyle.style_button(_action, color)
	_then = then
	popup()


## Shows the picture as a dark shape, for things not discovered yet.
func hide_picture() -> void:
	_picture.modulate = Zompedia.UNKNOWN


## Gives a whole scene more room, as far as the screen has it.
func enlarge_picture() -> void:
	var screen := get_viewport_rect().size
	if screen.y > screen.x:
		_picture.custom_minimum_size.y = SCENE_HEIGHT
