class_name PrivacyPanel
extends Dialog
## What the game does with the player's data, opened from the settings. Google
## Play wants this inside the game too. The full text is docs/privacy/index.html:
## change both whenever the game starts to use the internet, sign-in or something new to buy.

const TEXTS: Array[String] = [
	"Dead Acres itself doesn't collect, share or sell anything about you.",
	"There are no accounts and no ads, and the game itself doesn't use the internet.",
	"If you buy a pack in the Store, Google Play takes the payment. We never see your card, and only see in Google's list of orders what was bought.",
	"Your farm and the numbers of your purchases are saved on your device. If you use Android's backups, Google keeps a copy in your own account.",
	"Photos of your farm stay in your gallery until you share them yourself.",
	"To delete everything, clear the game's data in Android's settings or uninstall the game.",
	"The full privacy policy is on the game's page on Google Play.",
]
const WIDTH := 760.0


func _init() -> void:
	super("Privacy")
	for text in TEXTS:
		rows.add_child(HudStyle.paragraph(text, 32, WIDTH))
