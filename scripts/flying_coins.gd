class_name FlyingCoins
extends Control
## Coins that fly from where gold was earned to the counter at the top.

const MOST := 8
const SECONDS := 0.55
const APART := 0.05
const COIN_SIZE := 56.0


func _init(amount: int, from: Vector2, to: Vector2) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var count := clampi(ceili(amount / 5.0), 1, MOST)
	ready.connect(func() -> void:
		var flight := create_tween().set_parallel()
		for index in count:
			var coin := HudStyle.coin(COIN_SIZE)
			coin.size = Vector2.ONE * COIN_SIZE
			coin.position = from - coin.size / 2.0
			add_child(coin)
			var start := coin.position
			var bend := start.lerp(to, 0.35) + Vector2(randf_range(-160, 160), randf_range(20, 160))
			var goal := to - coin.size / 2.0
			flight.tween_method(func(way: float) -> void:
				coin.position = start.lerp(bend, way).lerp(bend.lerp(goal, way), way),
				0.0, 1.0, SECONDS).set_delay(index * APART).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			flight.tween_callback(coin.hide).set_delay(index * APART + SECONDS)
		flight.chain().tween_callback(queue_free))
