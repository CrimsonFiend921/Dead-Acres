extends "res://tests/base.gd"
# Every menu is a farm stand that is as large as its page, and every window has a sign.
func _initialize() -> void:
	await start({"farm_size":7,"level":20,"gold":5000,"guide_done":true,"barn":{"col":0,"row":0,"level":1,"crops":{"carrot":30}},"present_day":"2099-01-01","structures":[{"id":"well","col":3,"row":0,"flipped":false}],"army":[Zombie.new(&"brutus").to_save()]})
	farm._celebrated_level = 20
	var titles: Dictionary = load("res://scripts/menu_icons.gd").TITLES
	for sideways: bool in [false, true]:
		await turn(sideways)
		for menu: StringName in farm._menu._pages:
			farm._toggle_menu(menu); await wait(0.5)
			var stand: Rect2 = farm._menu.stand_rect(); var page: Control = farm._menu._pages[menu].get_child(0)
			ok(stand.grow(1).encloses(page.get_global_rect()) and stand.position.y >= 0, "%s stands around its page: %s in %s" % [menu, page.get_global_rect(), stand])
			ok(farm._menu._stall.title.text == titles[menu] and farm._menu._stall.title.get_global_rect().size.x < stand.size.x, "the sign says %s" % menu)
			ok(not farm._menu.close_spot().intersects(farm._gold.get_global_rect()) and not farm._menu.close_spot().intersects(farm._brains.get_global_rect()), "Close is clear of the gold")
			await click(Vector2(stand.position.x + 50.0, stand.end.y - 90.0)); ok(farm._menu.current == menu, "a tap on the wall does nothing")
			farm._menu.close(); await wait(0.3)
		for dialog in [farm._settings_panel, farm._goals_panel]:
			if dialog == farm._goals_panel: dialog.open(farm.goals, farm.challenges, farm.event, false, farm.records, farm.experience.level)
			else: dialog.open()
			await wait(0.4)
			var board: Rect2 = dialog._sign.get_global_rect()
			ok(board.position.y >= 0 and board.encloses(dialog._title.get_global_rect()) and board.position.y < dialog._panel.get_global_rect().position.y, "the sign hangs on the window: %s" % board)
			dialog.set_title("A title that is much too long for any sign on this farm, really"); await wait(0.1)
			ok(dialog._sign.size.x <= dialog._panel.size.x and dialog._title.get_minimum_size().y <= dialog._title.size.y, "a long title gets a wider sign with smaller letters")
			dialog.dismiss(); await wait(0.3)
	finish()
