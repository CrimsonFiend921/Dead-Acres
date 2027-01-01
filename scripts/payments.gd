class_name Payments
extends Node
## Buys the packs of brains and gold through Google Play. The prices come from Google, and
## only Google ever sees how the player pays.
##
## A purchase must never get lost or count twice, even when the game is closed in the
## middle of it. So the farm puts what was bought and the purchase's token into the save
## together, and only then Google hears that the pack was handed over (it is "consumed").
## Until then Google names the purchase again each time the game asks. A token that is in the
## save already brings nothing more. What isn't handed over within three days, Google refunds.

## Something to tell the player.
signal said(message: String)
## Prices or a purchase changed, so the Store should look again.
signal changed

enum State {
	## This copy of the game isn't from Google Play.
	NO_PLAY,
	ASKING,
	READY,
	## Google Play didn't answer, for example without internet.
	NO_ANSWER,
}

const LIBRARY := "GodotGooglePlayBilling"
## What Google calls things that can be bought more than once.
const KIND := "inapp"
## Google's response codes.
const OK_CODE := 0
const CANCELLED := 1
const ALREADY_OWNED := 7
## Google's purchase states.
const PAID := 1
const PENDING := 2
const CONNECTING := 1

## Stands in for the library in the tests.
static var stand_in: Object = null
## The library lives as long as the game, while each farm has its own node.
static var _started: Object = null

var state := State.NO_PLAY
## Puts a paid pack into the farm and saves it: called with the token, the pack and how
## many. Only when it returns true is all of it safely in the save.
var hand_over: Callable

var _google: Object = null
var _prices: Dictionary[String, String] = {}
## Packs whose payment isn't through yet, such as with cash at a shop.
var _pending: Array[String] = []
## The pack that Google's window is open for.
var _paying := ""
## Tokens that Google is being told about right now.
var _finishing: Array[String] = []


## The build from GitHub has the library too, but Google sells nothing in a copy that didn't
## come from Google Play.
static func library() -> Object:
	if stand_in:
		return stand_in
	if OS.is_debug_build() or not Engine.has_singleton(LIBRARY):
		return null
	return Engine.get_singleton(LIBRARY)


static func ids() -> PackedStringArray:
	var sold := PackedStringArray()
	for id in PaidItems.ALL:
		if PaidItems.ALL[id].has("dollars"):
			sold.append(id)
	return sold


func start() -> void:
	_google = library()
	if _google == null:
		return
	if _started != _google:
		_started = _google
		_google.initPlugin()
	_google.connect("connected", _ask)
	_google.connect("connect_error", func(_code: int, _message: String) -> void: _fail())
	_google.connect("query_product_details_response", _take_prices)
	_google.connect("query_purchases_response", _take_purchases)
	_google.connect("on_purchase_updated", _take_answer)
	_google.connect("consume_purchase_response", _take_finished)
	check()


## Asks Google for the prices and for purchases that aren't handed over yet. The farm calls
## this when it opens, when the player comes back to the game, and when the Store opens.
func check() -> void:
	if _google == null:
		return
	if state != State.READY:
		_set_state(State.ASKING)
	if _google.isReady():
		_ask()
	elif _google.getConnectionState() != CONNECTING:
		_google.startConnection()


## The price in the player's own money, or empty if Google hasn't told it.
func price(id: StringName) -> String:
	return _prices.get(String(id), "")


func is_pending(id: StringName) -> bool:
	return String(id) in _pending


func is_paying() -> bool:
	return not _paying.is_empty()


## Opens Google's window, which shows the price again and asks for the payment. Returns
## false if it didn't open.
func buy(id: StringName) -> bool:
	if _google == null or price(id).is_empty() or is_pending(id) or is_paying():
		return false
	_paying = id
	var answer: Dictionary = _google.purchase(String(id), "", "", false)
	var code: int = answer.get("response_code", -1)
	if code != OK_CODE:
		_paying = ""
		_explain(code)
		check()
	changed.emit()
	return code == OK_CODE


func _ask() -> void:
	_google.queryProductDetails(ids(), KIND)
	_google.queryPurchases(KIND, false)


func _take_prices(answer: Dictionary) -> void:
	if answer.get("response_code", -1) != OK_CODE:
		_fail()
		return
	_prices.clear()
	for product: Dictionary in answer.get("product_details", []):
		var offers: Variant = product.get("one_time_purchase_offer_details_list")
		if offers != null and not offers.is_empty():
			_prices[product["product_id"]] = offers[0]["formatted_price"]
	_set_state(State.READY)


## Everything that was paid for and not handed over yet.
func _take_purchases(answer: Dictionary) -> void:
	if answer.get("response_code", -1) != OK_CODE:
		return
	_pending.clear()
	# Whatever came of the window, its purchase would be in this list.
	_paying = ""
	for purchase: Dictionary in answer.get("purchases", []):
		_take(purchase)
	changed.emit()


## What came of Google's window. A payment that was pending also arrives here.
func _take_answer(answer: Dictionary) -> void:
	_paying = ""
	var code: int = answer.get("response_code", -1)
	if code == OK_CODE:
		for purchase: Dictionary in answer.get("purchases", []):
			_take(purchase)
			if purchase["purchase_state"] == PENDING:
				said.emit("Waiting for your payment.")
	else:
		_explain(code)
		if code != CANCELLED:
			# It may have gone through all the same.
			check()
	changed.emit()


func _take(purchase: Dictionary) -> void:
	var sold := ids()
	var packs := Array(purchase["product_ids"]).filter(func(id: String) -> bool: return id in sold)
	if packs.is_empty():
		# From a newer version, perhaps. Unfinished, so that Google keeps or refunds it.
		push_warning("Bought something this version doesn't know.")
		return
	var token: String = purchase["purchase_token"]
	if purchase["purchase_state"] == PENDING:
		for id: String in packs:
			if id not in _pending:
				_pending.append(id)
		return
	if purchase["purchase_state"] != PAID or token in _finishing:
		return
	for id: String in packs:
		_pending.erase(id)
	if hand_over.call(token, StringName(packs[0]), maxi(1, int(purchase.get("quantity", 1)))):
		_finishing.append(token)
		_google.consumePurchase(token)


## If this failed, Google names the purchase again at the next check.
func _take_finished(answer: Dictionary) -> void:
	_finishing.erase(answer.get("token", ""))


func _explain(code: int) -> void:
	if code == ALREADY_OWNED:
		said.emit("You paid for this one already. It is on its way.")
	elif code != CANCELLED:
		said.emit("The purchase didn't go through. If you were charged, your pack still comes.")


func _fail() -> void:
	# Prices from before still hold while the connection comes and goes.
	_set_state(State.READY if not _prices.is_empty() else State.NO_ANSWER)


func _set_state(to: State) -> void:
	state = to
	changed.emit()
