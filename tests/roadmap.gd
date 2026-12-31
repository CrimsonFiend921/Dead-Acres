extends "res://tests/base.gd"
## The roadmap behind the planks: its button, all stops with their pictures, both ways of holding the phone.
func _initialize() -> void:
	await start({"farm_size": 7, "guide_done": true, "farmer": "man", "level": 8, "barn": {"col": 0, "row": 0, "crops": {}}})
	var panel: RoadmapPanel = farm._roadmap_panel
	var next := RoadmapPanel.STOPS.filter(func(stop: Dictionary) -> bool: return stop["when"] == RoadmapPanel.When.NEXT)
	ok(next.size() == 1, "one stop comes next")
	for stop in RoadmapPanel.STOPS:
		var art := RoadmapPanel.picture(stop["id"])
		ok(stop["feature"] != "" and stop["text"] != "", "it names what is new in %s" % stop["id"])
		ok(art != null and absf(art.get_width() / float(art.get_height()) - 4.0 / 3.0) < 0.02, "a large picture for %s" % stop["id"])
	for sideways: bool in [false, true]:
		await turn(sideways); await wait(0.3)
		await tap("Menu"); await wait(0.4); await shot("roadmap_menu_%s" % sideways)
		var screen := root.get_visible_rect(); var inside := true
		for button: Control in farm._icons._panel.find_children("*", "BaseButton", true, false): inside = inside and screen.encloses(button.get_global_rect())
		ok(inside, "the menu fits, sideways: %s" % sideways)
		await tap("Roadmap"); await wait(0.5); await shot("roadmap_%s" % sideways)
		ok(panel.visible and not farm._icons.is_open, "it opens")
		ok(screen.encloses(panel._panel.get_global_rect()), "it fits the screen: %s" % panel._panel.get_global_rect())
		ok(panel._frames.size() == RoadmapPanel.STOPS.size(), "every stop is there")
		var list := panel._list
		var said := panel._stops.find_children("*", "Label", true, false).map(func(line: Label) -> String: return line.text)
		ok([said.count(RoadmapPanel.EXTRAS[0]), said.count(RoadmapPanel.EXTRAS[1]), said.count(RoadmapPanel.CROPS), said.count(RoadmapPanel.RECIPES)] == [6, 6, 3, 2], "every coming update lists what it brings besides")
		ok(panel._stops.find_children("*", "Control", true, false).all(func(part: Control) -> bool: return part.mouse_filter != Control.MOUSE_FILTER_STOP), "nothing stops a drag")
		ok(not sideways or panel._scroll.get_v_scroll_bar().max_value <= panel._scroll.size.y + 1.0, "sideways it only goes to the right")
		for part in RoadmapPanel.STOPS.size() - 1: list.ensure_control_visible(panel._stops.get_child(part + 1)); await wait(0.2); await shot("roadmap_stop%d_%s" % [part + 1, sideways])
		list.set("scroll_horizontal" if sideways else "scroll_vertical", 100000); await wait(0.2); await shot("roadmap_end_%s" % sideways)
		ok(list.get_global_rect().grow(4).encloses((panel._stops.get_child(-1) as Control).get_global_rect()), "down to the end")
		panel.dismiss(); await wait(0.4)
		ok(not panel.visible, "it closes")
	finish()
