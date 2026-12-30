extends "res://tests/base.gd"
## What the phone is asked to tell about, and never at night.


func _initialize() -> void:
	const NOON := 12 * 3600
	ok(Reminders.plan(0, 0, 0, 0, NOON).is_empty() and Reminders.plan(60, 0, 0, 0, NOON).is_empty(), "nothing to tell")
	ok(Reminders.plan(3600, 0, 0, 600, NOON).map(func(r: Dictionary) -> int: return r["in"]) == [3600, 600], "two")
	ok(Reminders.wait_for_day(3600, 21 * 3600 + 1800) == 10 * 3600 + 1800, "half past ten waits until 8")
	ok(Reminders.wait_for_day(3600, 2 * 3600) == 6 * 3600, "3 am waits until 8")
	ok(Reminders.wait_for_day(3600, 8 * 3600) == 3600, "9 am does not wait")
	var now := Time.get_unix_time_from_system()
	await start({"farm_size": 6, "level": 5, "energy": 50, "energy_at": now, "barn": {"col": 0, "row": 0, "crops": {}}, "present_day": "2099-01-01",
		"plots": [{"col": 3, "row": 3, "state": "GROWING", "crop": "potato", "planted_at": now, "grow_seconds": 2700},
			{"col": 4, "row": 3, "state": "GROWING", "crop": "tomato", "planted_at": now, "grow_seconds": 900}],
		"army": [{"type": "shambo", "mutation": "", "meal": "", "helping": false, "back_at": 0}]})
	ok(farm._plan_reminders().size() == 2 and farm._plan_reminders()[0]["title"].contains("crops"), "%s" % [farm._plan_reminders()])
	farm._settings_panel.open()
	await wait(0.4)
	await shot("r_settings")
	await tap("Reminders on my phone: off")
	ok(GameSettings.has_reminders(), "turned on")
	GameSettings.set_reminders(false)
	farm.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	farm.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	finish()
