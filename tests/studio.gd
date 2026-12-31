extends "res://tests/base.gd"
# The studio's clip: it plays before the title screen, touching doesn't skip it, and it never comes back.
const STUDIO := "res://scenes/studio.tscn"
func open() -> Control:
	change_scene_to_file(STUDIO); await frames(4)
	return current_scene as Control
## Where the name is in each clip, in its own pixels.
const KEEP := {false: Rect2(60, 825, 975, 290), true: Rect2(500, 405, 940, 275)}
func keeps(studio: Control, sideways: bool) -> bool:
	var fit: float = studio._clip.size.x / studio._clip.get_video_texture().get_width(); var part: Rect2 = KEEP[sideways]
	return studio.get_rect().encloses(Rect2(studio._clip.position + part.position * fit, part.size * fit))
func fills(studio: Control) -> bool:
	var all: Rect2 = studio._clip.get_rect()
	for mirror: Control in studio._mirrors: all = all.merge(mirror.get_rect())
	return all.grow(0.5).encloses(studio.get_rect())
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
		ok(studio._clip.is_playing() and fills(studio), "%s: the clip fills the screen %s in %s" % [name, studio._clip.get_rect(), studio.size]); await shot("studio_1_" + name)
		ok(studio._clip.bus == &"Effects" and studio._clip.stream != null and AudioServer.get_bus_index("Effects") > 0, "%s: its sound follows the sound setting" % name)
		ok(studio._clip.stream.resource_path.get_file() == "clip_%s.ogv" % name, "%s: its own clip" % name)
		await reach(studio, 2.5)
		ok(keeps(studio, sideways), "%s: the name shows whole" % name); await shot("studio_2_" + name)
		# Other phones and tablets.
		for shape: float in [0.42, 0.45, 0.5, 0.5625, 0.75]:
			studio.set_anchors_preset(Control.PRESET_TOP_LEFT)
			studio.size = Vector2(2000, 2000 * shape) if sideways else Vector2(2000 * shape, 2000); studio._fit_to_screen()
			ok(keeps(studio, sideways) and fills(studio), "%s: whole on a screen of %s" % [name, studio.size])
		studio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for i in 400:
			if studio.is_leaving: break
			await frames()
		ok(studio._has_ended and studio.is_leaving, "%s: the title screen comes when the clip ends" % name)
		await wait(0.4); await shot("studio_3_" + name); await wait(0.5)
		ok(current_scene.name == "Intro", "%s: the title screen follows" % name); await shot("studio_4_" + name)
		ok(root.find_children("*", "CanvasLayer", false, false).is_empty(), "%s: nothing is left lying over it" % name)
	# Turning the phone in the middle.
	await turn(false); var turned: Control = await open(); await reach(turned, 2.0); await turn(true)
	ok(turned._clip.is_playing() and turned._is_sideways and fills(turned) and keeps(turned, true) and absf(turned._clip.stream_position - 2.0) < 0.3, "turning the phone goes on with the other clip at %s" % turned._clip.stream_position); await frames(10); await shot("studio_turned")
	await wait(0.2)
	# Touching never skips it: from before it starts, taps, a held finger, a swipe, a key.
	var middle := root.get_visible_rect().get_center()
	change_scene_to_file(STUDIO); await frames(2); var kept: Control = current_scene
	await click(middle); await reach(kept, 0.4); await click(middle)
	ok(is_instance_valid(kept) and not kept.is_leaving, "a touch while the game opens skips nothing")
	if is_instance_valid(kept) and not kept.is_leaving:
		await reach(kept, 2.0); await click(middle); await click(middle)
		press(middle, true); await wait(0.6); press(middle, false); await drag(middle, middle + Vector2(0, 300))
		var key := InputEventKey.new(); key.keycode = KEY_SPACE; key.pressed = true; root.push_input(key); await frames(2)
		ok(not kept.is_leaving, "taps, a held finger, a swipe and a key skip nothing")
		await reach(kept, 4.8); ok(not kept.is_leaving, "the clip plays to its end"); await wait(1.0)
	ok(current_scene.name == "Intro", "the title screen after that")
	# A clip that can't be played.
	var broken: Control = load(STUDIO).instantiate(); broken.has_clip = false; change_scene_to_node(broken); await wait(1.0)
	ok(current_scene.name == "Intro", "without a clip the title screen comes right away")
	# From the farm back to the title screen.
	await turn(false); await start({"guide_done": true, "level": 5}); ok(farm.INTRO_SCENE != STUDIO, "Home leads to the title screen, not to the clip")
	finish()
