class_name Waiting
extends RefCounted
## Everything on the farm that waits for the player, wherever it stands.

var farm: Farm


func _init(of: Farm) -> void:
	farm = of


## Every line has a "picture", a "text", and "go", which leads there.
func lines() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var first := Ground.NO_CELL
	var ripe := 0
	for cell in farm.plots:
		if farm.plots[cell].state == Plot.State.READY:
			ripe += 1
			first = cell if first == Ground.NO_CELL else first
	if farm.barn and farm.barn.stored() >= farm.barn.capacity():
		_add(list, Structure.texture(&"silo"), "Your barn is full", _look_at.bind(farm.barn_cells))
	if ripe > 0:
		_add(list, Sprites.crop(farm.plots[first].crop_id), "Crops ready to harvest: %d" % ripe, _look_at.bind(Rect2i(first, Vector2i.ONE)))
	for workshop: Workshop in farm._homecoming._ready_ones(Workshop):
		if not workshop is SentryFence and not workshop.is_empty():
			_add(list, workshop.product_picture(), "Ready: %s (%s)" % [Structure.title(workshop.id), workshop.product_title()], _look_at.bind(workshop.cells))
	var graves := farm._homecoming._ready_ones(Grave)
	if not graves.is_empty():
		_add(list, preload("res://assets/sprites/terrain/grave_plot_fresh.png"), "Zombies waiting in their graves: %d" % graves.size(), _look_at.bind(graves[0].cells))
	var fences := farm._homecoming._ready_ones(SentryFence)
	if not fences.is_empty():
		_add(list, HudStyle.COIN, "Your sentry fence caught a neighbor", _look_at.bind(fences[0].cells))
	if farm._has(&"order_board"):
		var orders := range(farm.orders.list.size()).filter(func(index: int) -> bool:
			return farm.orders.is_open(index) and Orders.can_fill(farm.orders.list[index], farm.barn)).size()
		orders += int(farm.orders.has_daily() and Orders.can_fill(farm.orders.daily, farm.barn))
		if orders > 0:
			_add(list, Structure.texture(&"order_board"), "Orders you can fill: %d" % orders, func() -> void: farm._order_panel.open(farm.orders, farm.barn))
	var rewards := farm.goals.reached().size() + farm.challenges.waiting() + farm.event.waiting()
	if rewards > 0:
		_add(list, preload("res://assets/sprites/ui/gift_box.png"), "Rewards to collect in Goals: %d" % rewards, farm._open_goals)
	if farm.energy.amount == farm.energy.full and farm._keeper.defenders().size() >= InvasionPicker.FEWEST and farm.brain_days.left() > 0:
		_add(list, preload("res://assets/icons/energy.png"), "Your zombies have all of their energy", farm._toggle_menu.bind(&"invasion"))
	if farm.dog and farm.dog.spot != Ground.NO_CELL:
		_add(list, preload("res://assets/sprites/farmer/dog_bark.png"), "Your dog found something", _look_at.bind(Rect2i(farm.dog.spot, Vector2i.ONE)))
	return list


func _add(list: Array[Dictionary], picture: Texture2D, text: String, go: Callable) -> void:
	list.append({"picture": picture, "text": text, "go": go})


func _look_at(cells: Rect2i) -> void:
	farm._view.center_view(cells)
	var here: Node = farm.barn if cells == farm.barn_cells else farm.plots.get(cells.position, farm.structures.get(cells.position))
	if here and here.has_method(&"wobble"):
		here.wobble()
