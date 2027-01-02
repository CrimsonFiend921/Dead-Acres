class_name PrivacyPanel
extends Dialog
## What the game does with the player's data, opened from the settings. Google
## Play wants this inside the game too. The full text is docs/privacy/index.html:
## change both whenever the game starts to use the internet for something else, payments or saves online.

const TEXTS: Array[String] = [
	"Crimson Games gets no information about you from Dead Acres, and sells nothing about you.",
	"There are no ads and no purchases. You can play without an account and without the internet.",
	"Google Play Games can sign you in. Google then shows the game your player name, and collects data about how its sign-in works. Google's privacy policy covers this.",
	"Your farm is saved on your device. If you use Android's backups, Google keeps a copy in your own account.",
	"Photos of your farm stay in your gallery until you share them yourself.",
	"To delete everything, clear the game's data in Android's settings or uninstall the game. You can delete your Play Games data at play.google.com/games/profile.",
	"The full privacy policy is on the game's page on Google Play.",
]
const WIDTH := 760.0


func _init() -> void:
	super("Privacy")
	for text in TEXTS:
		rows.add_child(HudStyle.paragraph(text, 32, WIDTH))
