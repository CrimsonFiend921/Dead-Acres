extends "res://tests/base.gd"
# The studio's clip: it plays before the title screen, a tap skips it, and it never comes back.
const STUDIO := "res://scenes/studio.tscn"
func open() -> Control:
	change_scene_to_file(STUDIO); await frames(4)
	return current_scene as Control
func whole(studio: Control) -> bool:
	return studio.get_rect().grow(0.5).encloses(studio._clip.get_rect())
func fills(studio: Control) -> bool:
	return studio._clip.get_rect().grow(0.5).encloses(studio.get_rect())
func reach(studio: Control, second: float) -> void:
	for i in 400:
		if studio._clip.stream_position >= second: return
		await frames()
func _initialize() -> void:
	if DisplayServer.get_name() == "headless": root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ok(ProjectSettings.get_setting("application/run/main_scene") == STUDIO, "the game opens with the clip")
	await frames(2)
	for sideways: bool in [false, true]:
		var name := "sideways" if sideways else "upright"
		await turn(sideways)
		var studio: Control = await open()
		await reach(studio, 0.7)
		ok(studio._clip.is_playing() and fills(studio), "%s: the warrior fills the screen %s in %s" % [name, studio._clip.get_rect(), studio.size]); await shot("studio_1_" + name)
		await reach(studio, 1.6); await frames(2)
		ok(whole(studio), "%s: the whole name shows" % name)
		for i in 400:
			if studio._has_ended: break
			await frames()
		await frames(6)
		ok(studio._has_ended and whole(studio) and not studio.is_leaving, "%s: the name stays a moment" % name); await shot("studio_2_" + name)
		await wait(0.85); await shot("studio_3_" + name); await wait(0.5)
		ok(current_scene.name == "Intro", "%s: the title screen follows" % name); await shot("studio_4_" + name)
		ok(root.find_children("*", "CanvasLayer", false, false).is_empty(), "%s: nothing is left lying over it" % name)
	# Turning the phone in the middle.
	await turn(false); var turned: Control = await open(); await reach(turned, 0.5); await turn(true)
	ok(whole(turned) and turned._clip.is_playing(), "turning the phone keeps it playing"); await shot("studio_turned")
	# A tap, and more taps.
	await click(root.get_visible_rect().get_center()); ok(turned.is_leaving, "a tap skips it")
	await click(root.get_visible_rect().get_center()); await wait(0.8)
	ok(current_scene.name == "Intro", "the title screen after a tap")
	# A clip that can't be played.
	var broken: Control = load(STUDIO).instantiate(); broken.has_clip = false; change_scene_to_node(broken); await wait(1.0)
	ok(current_scene.name == "Intro", "without a clip the title screen comes right away")
	# From the farm back to the title screen.
	await turn(false); await start({"guide_done": true, "level": 5}); ok(farm.INTRO_SCENE != STUDIO, "Home leads to the title screen, not to the clip")
	finish()
