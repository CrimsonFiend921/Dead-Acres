extends "res://tests/base.gd"
## Signing in with Google Play Games, with a stand-in for Google.


class Google:
	extends RefCounted
	var busy := false
	var inside := false
	var player := "Bob"
	var checks := 0
	var tries := 0

	func check(_activity: Object) -> void:
		checks += 1

	func signIn(_activity: Object) -> void:
		tries += 1
		busy = true

	func isBusy() -> bool:
		return busy

	func isSignedIn() -> bool:
		return inside

	func playerName() -> String:
		return player


func _initialize() -> void:
	await start({"farm_size": 6, "level": 5, "barn": {"col": 0, "row": 0, "crops": {}}, "present_day": "2099-01-01"})
	var games: Node = root.get_node("PlayGames")
	ok(not games.is_available(), "only on a phone")
	farm._settings_panel.open()
	await wait(0.4)
	ok(not farm._settings_panel._sign_in.visible, "no button without Google Play")
	farm._settings_panel.dismiss()
	await wait(0.6)
	ok(not farm._ask_panel.visible and not GameSettings.offered_sign_in(), "and no question")

	var google := Google.new()
	games.connect_to(google, null)
	ok(google.checks == 1, "asks Google how it went")
	await wait(1.0)
	ok(farm._ask_panel.visible and GameSettings.offered_sign_in(), "offers to sign in")
	await shot("sign_in_question")
	await tap("Close")
	await wait(1.0)
	ok(google.tries == 0 and not farm._ask_panel.visible, "only once")

	farm._settings_panel.open()
	await wait(0.4)
	await shot("sign_in_settings")
	await tap("Sign in")
	ok(google.tries == 1 and games.is_busy and farm._settings_panel._sign_in.disabled, "signs in from Settings")
	games.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	ok(google.checks == 1, "coming back from Google's window doesn't ask twice")
	google.busy = false
	await wait(0.5)
	ok(farm._settings_panel._account.text.begins_with("That didn't work") and not farm._settings_panel._sign_in.disabled, "says so if it failed")
	await tap("Sign in")
	google.inside = true
	google.busy = false
	await wait(0.5)
	ok(farm._settings_panel._account.text == "Signed in as Bob" and not farm._settings_panel._sign_in.visible, "signed in")
	await shot("sign_in_done")

	google.inside = false
	games.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await wait(0.5)
	ok(not games.is_signed_in and games.player_name.is_empty() and farm._settings_panel._sign_in.visible, "signed out in the Play Games app")
	finish()
