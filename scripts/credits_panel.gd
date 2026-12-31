class_name CreditsPanel
extends Dialog
## The studio, and who made the parts of the game that came from elsewhere, opened
## from the settings. The license of the music allows its use only with this credit, so
## a new piece in assets/music/ needs its line in MUSIC. The same goes for the
## cat's hiss. The other sounds need no credit, see assets/sounds/README.md.

const MUSIC: Array[String] = ["Marty Gots a Plan", "One-eyed Maestro"]
const MUSIC_LICENSE := "Licensed under Creative Commons: By Attribution 4.0"
const MUSIC_LINK := "https://creativecommons.org/licenses/by/4.0/"
const HISS := "Cat hiss: cmusounddesign (freesound.org/s/71899)\nLicensed under Creative Commons: By Attribution 3.0\nhttps://creativecommons.org/licenses/by/3.0/"
const WIDTH := 760.0
## The studio's logo on a see-through background. A new one goes into the same file, in any shape.
const LOGO := preload("res://assets/studio/logo.png")
const LOGO_WIDTH := 600.0


func _init() -> void:
	super("Credits")
	rows.add_child(HudStyle.label("A game by Crimson Games", 42))
	rows.add_child(HudStyle.picture(LOGO, Vector2(LOGO_WIDTH, LOGO_WIDTH * LOGO.get_height() / LOGO.get_width())))
	rows.add_child(HudStyle.label("Music", 42))
	_add_names("\n".join(MUSIC.map(func(piece: String) -> String: return "\"%s\"" % piece))
			+ "\nKevin MacLeod (incompetech.com)\n%s\n%s" % [MUSIC_LICENSE, MUSIC_LINK])
	rows.add_child(HudStyle.paragraph("The music was shortened so that it repeats smoothly.", 28, WIDTH))
	rows.add_child(HudStyle.label("Sounds", 42))
	_add_names(HISS)
	rows.add_child(HudStyle.paragraph("The volume of this sound was changed.", 28, WIDTH))
	rows.add_child(HudStyle.label("Made with", 42))
	_add_names("Godot Engine (godotengine.org/license)\nFredoka (SIL Open Font License 1.1)\nGoogle Play Billing add-on for Godot (MIT License)")


## Names and licenses stay as they are in every language.
func _add_names(text: String) -> void:
	var names := HudStyle.paragraph("", 28, WIDTH)
	names.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	names.text = text
	rows.add_child(names)
