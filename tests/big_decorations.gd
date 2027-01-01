extends "res://tests/base.gd"
## Decorations that cover several cells: placing, turning and moving them, walking around them, and
## farms from when they were all one cell large.
var home := {"farm_size": 9, "level": 90, "gold": 5000, "guide_done": true, "present_day": "2099-01-01",
	"barn": {"col": 0, "row": 0, "level": 0, "crops": {}}}


func standing(id: StringName) -> Array:
	var found := {}
	for structure: Structure in farm.structures.values():
		if structure.id == id: found[structure] = true
	return found.keys()


func _initialize() -> void:
	# Every picture fits the cells it covers.
	for id: StringName in Structure.CATALOG:
		var span := Structure.span(id)
		var rect := Structure.sprite_rect(id, false)
		ok(Structure.span(id, true) == Vector2i(span.y, span.x) and rect.size.x <= (span.x + span.y) * FarmMap.TILE.x / 2.0 * 1.25 and rect.end.y <= (span.x + span.y) * FarmMap.TILE.y / 4.0 * 1.35,
				"%s: %d x %d" % [id, span.x, span.y])
	await start(home)
	farm.inventory.add(&"ferris_wheel", 2)
	farm._builder.start_placing(&"ferris_wheel"); await wait(0.2)
	ok(farm._marker.cells.size == Vector2i(2, 3), "two by three")
	farm._builder.move_preview(Vector2i(8, 8)); ok(farm._marker.cells == Rect2i(7, 6, 2, 3), "kept on the farm")
	farm._builder.rotate(); ok(farm._marker.cells == Rect2i(6, 6, 3, 2), "turned at the edge: %s" % farm._marker.cells)
	farm._confirm(); await wait(0.3); farm._stop()
	ok(standing(&"ferris_wheel").size() == 1 and farm.structures.size() == 6 and farm.structures.has(Vector2i(8, 7)) and not farm.structures.has(Vector2i(6, 8)), "it covers six cells")
	# Moved and turned with the pencil.
	farm._builder.start_editing(); farm._builder.pick_up(Vector2i(7, 7))
	farm._builder.rotate(); ok(farm._marker.cells == Rect2i(6, 6, 2, 3), "turned back"); farm._builder.back_out()
	ok(standing(&"ferris_wheel")[0].flipped and standing(&"ferris_wheel")[0].cells == Rect2i(6, 6, 3, 2), "and not, after Cancel")
	farm._builder.pick_up(Vector2i(7, 7)); farm._builder.rotate(); farm._builder.move_preview(Vector2i(3, 4)); farm._confirm(); await wait(0.2)
	ok(standing(&"ferris_wheel")[0].cells == Rect2i(3, 4, 2, 3) and farm.structures.size() == 6 and farm.structures.has(Vector2i(3, 6)), "moved and turned")
	farm._stop()
	# Nobody walks through it.
	ok(farm._farmer != null and range(3, 5).all(func(col: int) -> bool: return range(4, 7).all(func(row: int) -> bool: return farm._paths.is_blocked(FarmMap.to_world(Vector2(col, row))))), "nobody walks through it")
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(standing(&"ferris_wheel").size() == 1 and standing(&"ferris_wheel")[0].cells == Rect2i(3, 4, 2, 3) and farm.inventory.amount(&"ferris_wheel") == 1, "the same after saving")

	# A farm from before. One has room, one has to grow backwards, one is at the edge, and one is walled in.
	home["structures"] = [
		{"id": "fountain", "col": 4, "row": 0, "flipped": false}, {"id": "tiny_crypt", "col": 8, "row": 8, "flipped": false},
		{"id": "old_tractor", "col": 7, "row": 3, "flipped": true}, {"id": "rock", "col": 8, "row": 3, "flipped": false},
		{"id": "kings_tomb", "col": 4, "row": 6, "flipped": false}, {"id": "farmhouse", "col": 6, "row": 0, "flipped": false},
		{"id": "frog_pond", "col": 1, "row": 6, "flipped": false}]
	home["plots"] = []
	for cell in [Vector2i(3, 6), Vector2i(5, 6), Vector2i(4, 5), Vector2i(4, 7)]: home["plots"].append({"col": cell.x, "row": cell.y, "state": "PLOWED", "crop": "", "planted_at": 0.0})
	await start(home)
	ok(standing(&"fountain")[0].cells == Rect2i(4, 0, 2, 2) and standing(&"farmhouse")[0].cells == Rect2i(6, 0, 2, 2), "grows where there is room")
	ok(standing(&"tiny_crypt")[0].cells == Rect2i(7, 7, 2, 2), "backwards at the edge")
	ok(standing(&"old_tractor")[0].cells == Rect2i(6, 3, 2, 1) and standing(&"rock").size() == 1, "and beside a neighbor")
	ok(standing(&"kings_tomb").is_empty() and farm.inventory.amount(&"kings_tomb") == 1 and farm.plots.size() == 4, "without room it waits under Building")
	ok(standing(&"frog_pond").size() == 1 and farm.inventory.amount(&"frog_pond") == 0, "a won pond too")
	ok(&"larger_things" in farm._guide._queue or farm._guide._tip == &"larger_things", "and the player hears about it")
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.inventory.amount(&"kings_tomb") == 1 and standing(&"tiny_crypt")[0].cells == Rect2i(7, 7, 2, 2), "only once")
	# The shop, kitchen, windmill and silo were one cell large before. They keep what is going on in them.
	var cooking := Time.get_unix_time_from_system() + 5000.0
	home["structures"] = [{"id": "shop", "col": 3, "row": 0, "flipped": false}, {"id": "silo", "col": 8, "row": 8, "flipped": false},
		{"id": "windmill", "col": 6, "row": 2, "flipped": true}, {"id": "fountain", "col": 5, "row": 2, "flipped": false},
		{"id": "kitchen", "col": 4, "row": 6, "flipped": false, "level": 1, "dish": "juice", "started_at": cooking - 6000.0, "ready_at": cooking}]
	await start(home)
	ok(standing(&"shop")[0].cells == Rect2i(3, 0, 2, 2) and standing(&"silo")[0].cells == Rect2i(7, 7, 2, 2), "the shop and the silo grow")
	ok(farm.barn.silos == 1, "one silo counts once")
	var kitchen: Structure = standing(&"kitchen")[0]
	ok(kitchen.cells.size == Vector2i(2, 2) and not kitchen.cells.has_point(Vector2i(4, 6)) and kitchen.level == 1 and not kitchen.is_empty(), "a walled in kitchen moves, and keeps cooking: %s" % kitchen.cells)
	ok(standing(&"windmill")[0].cells == Rect2i(6, 2, 2, 2) and standing(&"fountain")[0].cells == Rect2i(4, 2, 2, 2), "buildings choose before decorations")
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.structures.size() == 20 and farm.barn.silos == 1 and standing(&"kitchen")[0].level == 1, "the same after saving")
	# On a full farm they stay where they were, and can still be used.
	var full: Array[Dictionary] = []
	for col in 5:
		for row in 5:
			if (col > 1 or row > 1) and Vector2i(col, row) not in [Vector2i(3, 3), Vector2i(4, 1)]: full.append({"col": col, "row": row, "state": "PLOWED", "crop": "", "planted_at": 0.0})
	var small := {"farm_size": 5, "level": 20, "gold": 500, "guide_done": true, "present_day": "2099-01-01", "barn": {"col": 0, "row": 0, "crops": {}}, "plots": full,
		"structures": [{"id": "shop", "col": 3, "row": 3, "flipped": false}, {"id": "silo", "col": 4, "row": 1, "flipped": false}]}
	await start(small)
	ok(farm.plots.size() == 19 and standing(&"shop")[0].cells == Rect2i(3, 3, 1, 1) and farm.barn.silos == 1, "nothing is lost on a full farm")
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.plots.size() == 19 and standing(&"shop").size() == 1 and standing(&"silo").size() == 1, "nor after saving")
	# A new farm has room for the barn and the shop. Without room, the shop opens anyway.
	small["structures"] = []
	await start(small)
	ok(not farm._can_build_shop(), "no room for a shop"); farm._open_shop(&"wheat"); await wait(0.4); ok(farm._menu.current == &"shop", "it still sells"); farm._menu.close()
	small["plots"] = []
	await start(small); ok(farm._can_build_shop(), "a new farm has room")
	# A full shop says the size.
	ok("Size: 2 x 3." in farm._shop.about(&"ferris_wheel") and not "Size" in farm._shop.about(&"rock"), "the shop says the size")
	finish()
