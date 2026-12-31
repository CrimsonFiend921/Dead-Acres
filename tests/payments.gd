extends "res://tests/base.gd"
# Buying packs for real money, with a stand-in for Google Play. What was paid for must arrive
# once, whatever happens in between.
var FARM := {"farm_size": 6, "level": 40, "early_level": 0, "gold": 100, "brains": 5, "guide_done": true, "farmer": "man", "barn": {"col": 0, "row": 0, "crops": {}}}


## Answers like Google Play does, with what was bought until it is handed over.
class GooglePlay:
	signal connected
	signal connect_error(code: int, message: String)
	signal query_product_details_response(answer: Dictionary)
	signal query_purchases_response(answer: Dictionary)
	signal on_purchase_updated(answer: Dictionary)
	signal consume_purchase_response(answer: Dictionary)
	var online := true
	var ready := false
	var can_finish := true
	var purchases: Array = []
	var windows: Array[String] = []
	var finished: Array[String] = []

	func initPlugin() -> void: pass
	func isReady() -> bool: return ready and online
	func getConnectionState() -> int: return 2 if isReady() else 0
	func startConnection() -> void:
		ready = online
		if online: connected.emit()
		else: connect_error.emit(2, "offline")
	func queryProductDetails(ids: PackedStringArray, kind: String) -> void:
		assert(kind == "inapp")
		query_product_details_response.emit({"response_code": 0, "product_details": Array(ids).map(func(id: String) -> Dictionary: return {"product_id": id, "one_time_purchase_offer_details_list": [{"formatted_price": "%d,99 €" % id.length()}]})})
	func queryPurchases(_kind: String, _suspended: bool) -> void:
		query_purchases_response.emit({"response_code": 0, "purchases": purchases.duplicate(true)} if online else {"response_code": 2})
	func purchase(id: String, _option: String, _offer: String, _personal: bool) -> Dictionary:
		windows.append(id)
		return {"response_code": 0}
	func consumePurchase(token: String) -> void:
		if can_finish:
			purchases = purchases.filter(func(one: Dictionary) -> bool: return one["purchase_token"] != token)
			finished.append(token)
		consume_purchase_response.emit({"response_code": 0 if can_finish else 2, "token": token})
	## What the player did in Google's window. State 1 is paid, 2 is pending.
	func pay(id: String, token: String, state := 1) -> void:
		purchases.append({"purchase_token": token, "product_ids": PackedStringArray([id]), "purchase_state": state, "quantity": 1})
	func answer(code := 0) -> void:
		on_purchase_updated.emit({"response_code": code, "purchases": purchases.duplicate(true)} if code == 0 else {"response_code": code})


func open(tab: String, id: StringName) -> void:
	farm._open_store(tab, id); await wait(0.4)


func _initialize() -> void:
	# A copy that isn't from Google Play, such as the one from GitHub.
	await start(FARM)
	await open("Brains", &"brains_large")
	ok(farm.payments.state == Payments.State.NO_PLAY and "This copy isn't from there" in farm._store.bar._about.text and find_button("Buy") == null, "another copy says that it can't sell"); await shot("pay_no_play")
	ok(not farm.payments.buy(&"brains_large"), "and doesn't")
	# Without internet, and then with it.
	var play := GooglePlay.new(); Payments.stand_in = play; play.online = false
	await start(FARM)
	await open("Gold", &"")
	ok(farm.payments.state == Payments.State.NO_ANSWER and "doesn't answer" in farm._store.bar._about.text, "no internet: %s" % farm._store.bar._about.text); await shot("pay_offline")
	play.online = true; farm.payments.check()
	await open("Brains", &"brains_large")
	ok(find_button("Buy") and find_button("Buy").text == "Buy for 12,99 €" and farm._store._cards[&"brains_large"]._note_text.text == "12,99 €", "Google's own price: %s" % farm._store._cards[&"brains_large"]._note_text.text); await shot("pay_offer")
	# Changing one's mind.
	await tap("Buy")
	ok(play.windows == ["brains_large"] and find_button("Buy") == null and farm.inventory.brains == 5, "Google's window opens once, and nothing comes before it is paid")
	play.answer(1); await wait(0.1)
	ok(find_button("Buy") != null and farm.inventory.brains == 5, "cancelled")
	# Paying.
	await tap("Buy"); play.pay("brains_large", "t1"); play.answer(); await wait(0.1); await shot("pay_thanks")
	ok(farm.inventory.brains == 405 and play.finished == ["t1"], "400 brains")
	ok(SaveFile.read()["brains"] == 405 and "t1" in SaveFile.read()["purchases"], "saved before Google hears of it")
	# The same purchase named again.
	play.pay("brains_large", "t1"); farm.payments.check(); play.answer(); await wait(0.1)
	ok(farm.inventory.brains == 405 and play.purchases.is_empty(), "not twice")
	# The game ends after the save, before Google heard that it was handed over.
	play.can_finish = false; await tap("Buy"); play.pay("brains_small", "t2"); play.answer(); await wait(0.1)
	ok(farm.inventory.brains == 435 and play.purchases.size() == 1, "handed over, but Google doesn't know")
	play.can_finish = true; await start(SaveFile.read())
	ok(farm.inventory.brains == 435 and play.finished.back() == "t2" and play.purchases.is_empty(), "finished at the next start, without more brains")
	# The game ends before it hears of the payment.
	play.pay("brains_medium", "t3"); await start(SaveFile.read())
	ok(farm.inventory.brains == 615 and "t3" in play.finished, "a payment from before the game was closed arrives")
	# The phone is full: Google must not hear of it.
	var path: String = SaveFile.path; SaveFile.path = "user://no_such_folder/farm.json"
	play.pay("brains_small", "t4"); farm.payments.check(); await wait(0.1)
	ok("t4" not in play.finished and play.purchases.size() == 1, "not finished without a save")
	SaveFile.path = path; farm.payments.check(); await wait(0.1)
	ok("t4" in play.finished and farm.inventory.brains == 645 and SaveFile.read()["brains"] == 645, "finished once it is saved, and counted once")
	# Gold, once a day, paid later at a shop.
	await open("Gold", &"gold_large"); await tap("Buy")
	play.pay("gold_large", "t5", 2); play.answer(); await wait(0.1); await shot("pay_pending")
	ok(farm.inventory.gold == 100 and "t5" not in play.finished and "isn't through yet" in farm._store.bar._about.text, "nothing while the payment is pending")
	# The farm starts over in the meantime. The pack still brings what it showed.
	var data: Dictionary = load("res://scripts/new_farm.gd").save_of(farm, [] as Array[StringName]); data["farmer"] = "man"; play.purchases[0]["purchase_state"] = 1
	var before: int = data["gold"]
	await start(data)
	ok(farm.experience.level < 40 and farm.inventory.gold == before + 231000 and "t5" in play.finished, "the gold that was promised: %d" % farm.inventory.gold)
	ok(not farm.paid_items.is_left(&"gold_large") and farm.paid_items.is_left(&"gold_small"), "once a day")
	await open("Gold", &"gold_large"); ok(find_button("Buy") == null, farm._store.bar._about.text); await shot("pay_had")
	# Something this version doesn't sell stays with Google.
	play.pay("unknown_thing", "t6"); farm.payments.check(); await wait(0.1)
	ok("t6" not in play.finished, "unknown things aren't finished"); play.purchases.clear()
	# A deleted farm takes nothing.
	farm._is_erased = true; play.pay("brains_small", "t7"); farm.payments.check()
	ok("t7" not in play.finished, "a deleted farm takes nothing"); play.purchases.clear()
	Payments.stand_in = null
	finish()
