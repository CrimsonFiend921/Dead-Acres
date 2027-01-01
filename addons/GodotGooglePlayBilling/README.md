Google Play purchases, for `scripts/payments.gd`. Version 3.3.0 from
https://github.com/godot-sdk-integrations/godot-google-play-billing/releases/tag/3.3.0
(MIT, see `LICENSE`), without its `BillingClient.gd`, because `addons/` stays out of the
export and the game talks to the library itself. To update, replace the files with those of
a newer release and check the method names in `scripts/payments.gd`.
