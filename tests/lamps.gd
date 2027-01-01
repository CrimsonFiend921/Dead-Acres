extends "res://tests/base.gd"
## Every lamp glows at night, also the ones that somebody carries.
const LEFT := [&"sentry_fence", &"greenhouse", &"farmhouse", &"zombie_hotel", &"kitchen", &"shop", &"windmill", &"lamp_post", &"moon_lamp", &"corner", &"campfire", &"jack_o_lantern", &"lit_tree", &"skull_candles", &"tiny_crypt", &"crooked_hut", &"big_cauldron", &"crystal_ball", &"popcorn_cart", &"ferris_wheel", &"kings_tomb", &"moon_monument", &"rock"]


func darker(hour: float) -> void:
	Daylight.forced_hour = hour; farm._follow_daylight(); await frames(3)


func _initialize() -> void:
	# A lamp is never outside of its picture, and every picture is in the game.
	var arts := {}
	for id: StringName in Structure.CATALOG:
		if not DecorSets.is_ready(id): continue
		for level in (Structure.MONUMENT_PIECES if id == Structure.MONUMENT else Upgrades.TOP + 1 if Upgrades.ALL.has(id) else 1): arts[Structure.texture(id, level).resource_path.get_file().get_basename()] = Structure.texture(id, level)
	for level in Barn.LEVELS.size(): arts[Barn.texture(level).resource_path.get_file().get_basename()] = Barn.texture(level)
	for name: String in LampGlow.SPOTS.data:
		if arts.has(name):
			ok(LampGlow.spots(arts[name]).all(func(spot: Array) -> bool: return Rect2(Vector2.ZERO, arts[name].get_size()).has_point(Vector2(spot[0], spot[1]))), "the lamps of %s" % name)
	ok(not LampGlow.has(Structure.texture(&"rock")) and not LampGlow.carries(&"pip") and LampGlow.carries(&"mort"), "only what has a lamp")
	# Also the lantern of a Mort that a crop changed, in every pose that holds it.
	for crop: StringName in ZombieTypes.MUTATIONS:
		for pose in ["idle", "walk_1", "walk_4", "attack_1", "attack_2", "emerge_2"]:
			if not LampGlow.has(Sprites.mixed(&"mort", crop, pose)): ok(false, "a lantern for Mort with %s, %s" % [crop, pose])
	await start({"farm_size": 14, "level": 60, "gold": 5000, "guide_done": true, "present_day": "2099-01-01", "barn": {"col": 0, "row": 0, "level": 0, "crops": {}}})
	var col := 3
	var row := 0
	for id: StringName in LEFT:
		var span := Structure.span(id)
		if col + span.x > 13: col = 0; row += 3
		farm._builder.add_structure(id, Rect2i(Vector2i(col, row), span), id == &"lamp_post"); col += span.x + 1
		if id == Structure.MONUMENT: farm.structures[Vector2i(col - 2, row)].level = 9
	farm._builder.add_structure(&"grave", Rect2i(0, 12, 1, 1), false)
	var grave: Node = farm.structures[Vector2i(0, 12)]
	grave.bury(&"mort", &"", 10.0); grave.finish_now()
	farm.army.add(Zombie.new(&"mort"))
	await wait(0.5); farm._view.fit_view()
	var lights := func() -> Array: return farm.find_children("*", "LampGlow", true, false).filter(func(glow: Node) -> bool: return glow.is_visible_in_tree() and not glow._on.is_empty() and not glow._on.all(func(lit: Array) -> bool: return not LampGlow.has(lit[0])))
	await darker(12.0); ok(lights.call().is_empty(), "no light by day"); await shot("n_day")
	await darker(22.0); await wait(0.2)
	var lit: Array = lights.call()
	ok(farm.barn._light in lit and grave._light in lit and lit.size() >= LEFT.size(), "%d glow at night" % lit.size())
	await shot("n_night")
	ok(lit.any(func(glow: Node) -> bool: return glow._bearer != null), "Mort's lantern too")
	await darker(18.75); ok(is_equal_approx(farm.barn._light.modulate.a, 0.5), "half as bright at dusk")
	await darker(22.0)
	farm._toggle_menu(&"shop") ; await wait(0.5); await shot("n_menu"); farm._menu.close(); await wait(0.3)
	for look: Array in [["home", 0], ["brack", 0]]:
		var yard: Control = load("res://scripts/rival_yard.gd").new(); yard.rival = StringName(look[0]); yard.size = root.get_visible_rect().size
		yard.modulate = Color(0.55, 0.6, 0.85)
		var over := CanvasLayer.new(); over.layer = 50; over.add_child(yard); root.add_child(over)
		await frames(3); await shot("n_yard_%s" % look[0])
		ok(yard._light._on.size() == (2 if look[0] == "home" else 1), "lanterns at %s" % look[0])
		over.queue_free()
	finish()
