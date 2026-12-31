extends "res://tests/base.gd"
func _initialize() -> void:
	await start({})
	var sound: Node = root.get_node("Sound")
	await wait(1.0)
	for piece: String in ["farm", "invasion"]:
		sound.play_music(piece); await wait(1.0)
		ok(sound._music.playing and sound._music.stream.loop and sound._music.stream.resource_path.ends_with(piece + ".ogg"), piece + " music plays and loops")
	ok(farm._settings_panel._credits.MUSIC.size() == 2, "a credit for each piece")
	ok("cmusounddesign" in farm._settings_panel._credits.HISS, "a credit for the hiss")
	for sideways: bool in [false, true]:
		await turn(sideways)
		var settings: Node = farm._settings_panel
		settings.open(); await wait(0.4); await shot("credits_settings_%s" % sideways)
		ok(sideways or settings._panel.size.y <= settings.size.y, "the settings fit")
		find_button("Credits").pressed.emit(); await wait(0.4); await shot("credits_%s" % sideways)
		ok(settings._credits.is_visible_in_tree() and settings._credits._panel.size.y <= settings._credits.size.y, "the credits fit")
		var logo: Array = settings._credits.find_children("*", "TextureRect", true, false).filter(func(part: TextureRect) -> bool: return part.texture == settings._credits.LOGO)
		ok(logo.size() == 1 and logo[0].is_visible_in_tree() and settings._credits._panel.get_global_rect().encloses(logo[0].get_global_rect()), "the studio's logo shows whole")
		settings._credits.dismiss(); await wait(0.3)
		ok(settings.visible and not settings._credits.visible, "back to the settings")
		await tap("Privacy"); await wait(0.4); await shot("privacy_%s" % sideways)
		ok(settings._privacy.is_visible_in_tree() and settings._privacy._panel.size.y <= settings._privacy.size.y, "the privacy page fits")
		settings._privacy.dismiss(); await wait(0.3)
		settings.dismiss(); await wait(0.3)
	finish()
