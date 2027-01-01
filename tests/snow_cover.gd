extends "res://tests/base.gd"
## Snow on buildings and decorations, in winter only.

var home := {"farm_size": 10, "level": 12, "gold": 5000, "present_day": "2099-01-01", "guide_done": true,
	"barn": {"col": 0, "row": 0, "level": 0, "crops": {}},
	"structures": [{"id": "gate", "col": 5, "row": 5, "flipped": true}, {"id": "well", "col": 7, "row": 2, "flipped": false}]}


func _initialize() -> void:
	# Everything that can stand on the farm has its snow, in every size it can have.
	var arts: Array[Texture2D] = []
	for level in Barn.LEVELS.size():
		arts.append(Barn.texture(level))
	for id: StringName in Structure.CATALOG:
		if not DecorSets.is_ready(id): continue
		for level in (Structure.MONUMENT_PIECES if id == Structure.MONUMENT else Upgrades.TOP + 1 if Upgrades.ALL.has(id) else 1):
			arts.append(Structure.texture(id, level))
	for art in arts:
		var snow := SnowCover.of(art)
		var fits := snow != null and snow.get_width() == art.get_width() + 2 * int(SnowCover.MARGIN) and snow.get_height() <= art.get_height() + 2 * int(SnowCover.MARGIN)
		ok(fits, "snow for %s" % art.resource_path.get_file())
	ok(SnowCover.of(Plot.SOIL) == null, "none on the soil")

	Seasons.forced = &"autumn"
	await start(home)
	await frames(3)
	ok(not SnowCover.lies(), "no snow in autumn")
	var redrawn := {"gate": 0, "barn": 0}
	var gate: Structure = farm.structures[Vector2i(5, 5)]
	gate.draw.connect(func() -> void: redrawn["gate"] += 1)
	farm.barn.draw.connect(func() -> void: redrawn["barn"] += 1)
	Seasons.forced = &"winter"
	farm._follow_season(); await frames(3)
	ok(SnowCover.lies() and redrawn["gate"] == 1 and redrawn["barn"] == 1, "winter covers what stands there: %s" % redrawn)
	farm._season_panel.dismiss(); await wait(0.3)
	gate._opened = 1.0; gate.queue_redraw(); await frames(1); await shot("snow_gate")
	ok(redrawn["gate"] >= 2, "a gate opens under its snow")
	farm._builder.start_placing(&"well"); await frames(3); await shot("snow_placing")
	ok(farm._marker._texture != null, "and so does what is being placed")
	farm._cancel(); await frames(2)
	Seasons.forced = &"spring"
	farm._follow_season(); await frames(3)
	ok(not SnowCover.lies() and redrawn["barn"] == 2, "gone in spring")
	finish()
