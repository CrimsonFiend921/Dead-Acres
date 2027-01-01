class_name PrivacyPanel
extends Dialog
## What the game does with the player's data, opened from the settings. Google
## Play wants this inside the game too. The full text is docs/privacy/index.html:
## change both whenever the game starts to use the internet, payments or sign-in.

const TEXTS: Array[String] = [
	"Dead Acres doesn't collect, share or sell anything about you.",
	"There are no accounts, no ads and no purchases, and the game doesn't use the internet.",
	"Your farm is saved on your device. If you use Android's backups, Google keeps a copy in your own account.",
	"Photos of your farm stay in your gallery until you share them yourself.",
	"To delete everything, clear the game's data in Android's settings or uninstall the game.",
	"The full privacy policy is on the game's page on Google Play.",
]
const WIDTH := 760.0


func _init() -> void:
	super("Privacy")
	for text in TEXTS:
		rows.add_child(HudStyle.paragraph(text, 32, WIDTH))
