extends SceneTree
## What the tests share: a farm to start from, and a player who taps on it.
## The tests start with the tutorials off, unless `teaches` is true.
var farm: Node
var teaches := false
## Leaves the question who the farmer is to the test.
var chooses := false
## Lets the farm win trophies. Their messages get in the way of the other tests.
var wins_trophies := false
## The same for the challenges of the day, which are picked at random.
var has_challenges := false
## The event of the week, which changes what things pay. Set WeeklyEvents.forced for one of them.
var has_events := false
## The crop that sells for twice as much today, which is picked at random.
var has_crop_of_day := false
## Crops that grow faster in their season and sell for more outside of it.
var has_season_bonus := false
## The rule of the endless invasion this week.
var has_week_rule := false
## A raid by the neighbors, which comes with a question.
var has_raids := false
## Leaves the screen that welcomes the player back open.
var shows_news := false
## Lets the farmer walk to each plot. Otherwise every job is done at once.
var takes_time := false
## Puts the chosen seed in the player's hand from the start, so that taps plant right away.
var holds_seed := true
## Lets the farmer wander off with nothing to do.
var strolls := false
## Keeps the view the game opens with.
var opens_close := false


func save_as(d: Dictionary) -> void:
	SaveFile.path = "user://%s.json" % get_script().resource_path.get_file().get_basename()
	for s in ["", ".bak"]: DirAccess.remove_absolute(SaveFile.path + s)
	if not d.is_empty(): SaveFile.write(d)


func start(d := {}) -> void:
	if is_instance_valid(farm): farm._is_erased = true
	# Without a screen the window is a tiny square. This keeps a phone's shape.
	if DisplayServer.get_name() == "headless":
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	save_as(d)
	if not has_events: load("res://scripts/weekly_events.gd").forced = &"none"
	load("res://scripts/crop_of_day.gd").forced = &"" if has_crop_of_day else &"none"
	load("res://scripts/seasons.gd").has_bonuses = has_season_bonus
	load("res://scripts/endless_week.gd").forced = &"" if has_week_rule else &"none"
	await frames()
	# LANGUAGE_TO_TEST=es plays in Spanish and lists what has no translation.
	var language := OS.get_environment("LANGUAGE_TO_TEST")
	Phrases.use(language if not language.is_empty() else "en")
	change_scene_to_file("res://scenes/farm.tscn")
	await frames(3)
	if shows_news: await wait(0.4)
	farm = current_scene
	if not teaches:
		for tip in farm._guide.CAN_WAIT: farm._guide.mark_seen(tip); farm._guide._queue.erase(tip)
	GameSettings.set_tutorials(teaches); farm._guide.is_done = not teaches; farm._guide.refresh()
	farm.golden_chance = 0.0
	farm._chores.has_pace = takes_time
	farm.strolls = strolls
	if holds_seed and not teaches: farm.hold_seed(true)
	# The whole farm in sight, so that every plot can be tapped.
	if not teaches and not opens_close: farm._view.fit_view()
	if not has_raids:
		farm.raids.next_at = 1e11
	if not has_challenges:
		farm.challenges.tasks.clear()
		farm.challenges.day = "9999-12-31"
	if not wins_trophies:
		farm.trophies.won.assign(farm.trophies.ALL.keys())
		farm._new_trophies.clear()
	await wait(0.4)
	if farm._farmer_panel.visible and not chooses: farm._farmer_panel.chosen.emit(&"man"); farm._farmer_panel.dismiss(); await wait(0.3)
	if farm._homecoming_panel.visible and not shows_news: farm._homecoming_panel.dismiss(); await wait(0.3)
	if farm._daily_panel.visible: farm._daily_panel.dismiss(); await wait(0.3)


## Turns the phone on its side, or upright again.
func turn(sideways: bool) -> void:
	Shape.forced = 2 if sideways else 1
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(2400, 1080) if sideways else Vector2i(1080, 2400)
	root.size_changed.emit()
	await frames(4)


# Rendering is off except around screenshots; needs --fixed-fps 60 so waits keep their game time.
func _init() -> void:
	RenderingServer.render_loop_enabled = false
	# The same luck every time.
	seed(7)
	Weather.forced = Weather.CLEAR
	Seasons.forced = &"summer"
	Holidays.forced = Holidays.NONE
	Daylight.forced_hour = 12.0


func _finalize() -> void:
	for text in Phrases.missing:
		# Names stay the same in every language.
		if text in ["Dead Acres", "Bob", "Big Bob"] or ZombieTypes.ALL.has(StringName(text.to_lower())): continue
		print("NO TRANSLATION ", text)


## Ends the test. Without this line in its log a test counts as failed, because the
## game itself can quit too.
func finish() -> void:
	print("FINISHED")
	quit()


func frames(n := 1) -> void:
	for i in n: await process_frame


func wait(s: float) -> void:
	await create_timer(s).timeout


## Saves a picture if SHOTS names a folder and there is a screen to draw on.
func shot(name: String) -> void:
	var folder := OS.get_environment("SHOTS")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	RenderingServer.render_loop_enabled = true
	await frames(5)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [folder, name])
	RenderingServer.render_loop_enabled = false


func ok(cond: bool, what: String) -> void:
	print("ok   " if cond else "FAIL ", what)


func at(cell: Vector2i) -> Vector2:
	return farm.get_canvas_transform() * FarmMap.to_world(cell)


func press(p: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down; e.position = p; e.global_position = p
	root.push_input(e, true)


func click(p: Vector2) -> void:
	press(p, true); await frames(2); press(p, false); await frames(3)


func drag(a: Vector2, b: Vector2) -> void:
	press(a, true)
	var last := a
	for i in range(1, 13):
		var e := InputEventMouseMotion.new()
		e.position = a.lerp(b, i / 12.0); e.global_position = e.position
		e.relative = e.position - last; e.button_mask = MOUSE_BUTTON_MASK_LEFT; last = e.position
		root.push_input(e, true); await frames(1)
	press(b, false); await frames(2)


func find_button(text: String, from: Node = root) -> BaseButton:
	for b in from.find_children("*", "BaseButton", true, false):
		if b.is_visible_in_tree() and (b.get("text") == text or b.name == text): return b
	return null


## As a player would, before tapping something further down a list.
func scroll_to(part: Control) -> void:
	var list := part.get_parent()
	while list and not list is ScrollContainer: list = list.get_parent()
	if list and not list.get_global_rect().encloses(part.get_global_rect()):
		list.ensure_control_visible(part)
		await frames(2)


func tap(text: String) -> void:
	var b := find_button(text)
	if b == null: print("FAIL no button ", text); return
	await scroll_to(b)
	await click(b.get_global_rect().get_center())
