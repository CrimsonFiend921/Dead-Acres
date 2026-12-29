class_name Invasion
extends CanvasLayer
## A battle on a neighbor's farm. The zombies shamble in one by one, in the
## order the player chose, and fight by themselves. Some get distracted by the
## thought of brains, and the player taps them back into the fight.

## `down` holds the zombies that were knocked out, `beaten` counts guards.
signal finished(is_won: bool, down: Array[Zombie], beaten: int)

## A fighter this far from the side of the screen can be seen and tapped.
const VIEW_EDGE := 70.0
## Hits do up to this much more or less harm, so no two battles go the same.
const LUCK := 0.3
const ENTER_SECONDS := 1.8
const HANDS_AT_START := 2
const NEXT_HAND_SECONDS := 3.5
## Chance per second that a zombie loses its focus.
const DREAM_CHANCE := 0.06
const TAP_REACH := 130.0
## The part of a hit that splashes on those close to the target.
const SPLASH := 0.4
const SPLASH_REACH := 1.4
## What the special moves do: reach in tiles, and their damage compared with a hit.
const MOVE_REACH := 2.4
## The farmhand's fork: how near the one behind has to stand, and how hard it is hit.
const STAB_REACH := 1.5
const STAB := 0.6
## How far the fork charge goes, ahead and to the sides, in tiles.
const CHARGE_REACH := Vector2(6.0, 1.2)
const CHARGE := 1.6
const BURST := 1.5
const POUND := 1.2
const STORM := 1.0
const STORM_TARGETS := 4
const SHIELD_SECONDS := 5.0
const SLEEP_SECONDS := 3.0
const KNOCK_BACK := 80.0
const THROW_SPEED := 900.0
## Where the fight takes place, as parts of the screen.
const LANES := Vector2(0.52, 0.8)
const END_PAUSE := 1.6
## How fast a battle goes after a tap on the speed button.
const FAST := 2
const NIGHT_COLOR := Color(0.26, 0.42, 0.62)

## Things the battle stops for once, until the player does them.
const LESSONS: Dictionary[StringName, String] = {
	&"dream": "%s is dreaming of brains and stopped fighting.\nTap it to wake it!",
	&"bolt": "%s is charged up!\nTap it to use its special move.",
}

var line: Array[Zombie] = []
## Lessons still to teach, and those the player has done here.
var lessons: Array[StringName] = []
var learned: Array[StringName] = []
## Whose farm this is, and how often it was beaten before.
var rival := Rival.FIRST
var wins := 0
var zombies: Array[Fighter] = []
var hands: Array[Fighter] = []
var is_over := false
## Special moves the player used.
var moves_used := 0
## Remembered for the next invasion, until the game closes.
static var is_fast := false

## The zombie the battle waits for the player to tap, or null.
var _pupil: Fighter
var _pointer := Pointer.new()
var _enter_in := 0.6
var _next_zombie := 0
var _hand_in := NEXT_HAND_SECONDS
var _next_hand := 0
var _hand_gap := NEXT_HAND_SECONDS
var _yard := RivalYard.new()
var _field := Node2D.new()
var _counts := HudStyle.label("", 44)
var _hint := Message.new()
var _is_night := Daylight.is_night()


func _init(marching: Array[Zombie], on_farm: StringName, won_before: int) -> void:
	layer = 5
	line = marching
	rival = on_farm
	wins = won_before
	_yard.rival = rival


func _ready() -> void:
	_yard.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_yard.gui_input.connect(_tap)
	add_child(_yard)
	_field.y_sort_enabled = true
	add_child(_field)
	var light := Daylight.color()
	_yard.modulate = light.lerp(NIGHT_COLOR, Daylight.darkness())
	_field.modulate = light
	var top := VBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 70
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := HudStyle.label(_headline(), 60)
	for text: Label in [title, _counts]:
		HudStyle.outline(text, 18)
	top.add_child(title)
	top.add_child(_counts)
	add_child(top)
	add_child(_hint)
	add_child(_pointer)
	_hint.sit_above(150)
	_hint.stays = true
	_hint.text = "Tap zombies that dream of brains or have a bolt!"
	var retreat := HudStyle.button("Retreat", Vector2(280, 96), 38, HudStyle.CARD)
	retreat.pressed.connect(retreat_now)
	var speed := HudStyle.button("", Vector2(180, 96), 38, HudStyle.CARD)
	speed.pressed.connect(func() -> void:
		is_fast = not is_fast
		_show_speed(speed))
	_show_speed(speed)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 24)
	buttons.add_child(retreat)
	buttons.add_child(speed)
	add_child(buttons)
	buttons.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	buttons.position.y -= 40
	Sound.play_music("invasion")
	for index in HANDS_AT_START:
		_send_hand()
	_show_counts()


func _process(delta: float) -> void:
	for round in FAST if is_fast else 1:
		step(minf(delta, 0.1))


func _show_speed(button: Button) -> void:
	button.text = "%dx" % (FAST if is_fast else 1)
	HudStyle.style_button(button, HudStyle.SELECTED if is_fast else HudStyle.CARD)


## Everyone still standing goes home, and the loot stays.
func retreat_now() -> void:
	if not is_over:
		_end(false)


func step(delta: float) -> void:
	if is_over or _pupil:
		return
	_enter_in -= delta
	if _enter_in <= 0.0 and _next_zombie < line.size():
		_enter_in = ENTER_SECONDS
		_send_zombie()
	_hand_in -= delta
	if _hand_in <= 0.0 and _next_hand < _guards():
		_hand_in = _hand_gap
		_send_hand()
	for fighter in zombies:
		if not fighter.is_down:
			if not fighter.is_dreaming() and not fighter.is_focused and fighter.anger <= 0.0 \
					and _is_in_view(fighter) and randf() < DREAM_CHANCE * delta * Natures.effect(fighter.zombie.nature, "dreams"):
				fighter.start_dreaming()
			fighter.act(delta, hands)
	for fighter in hands:
		if not fighter.is_down:
			fighter.act(delta, zombies)
	_teach()
	if _next_hand == _guards() and _standing(hands) == 0:
		_clear()
	elif _next_zombie == line.size() and _standing(zombies) == 0:
		_end(false)


## Stops the battle the first time a zombie needs the player's finger.
func _teach() -> void:
	for lesson in lessons:
		for fighter in zombies:
			if fighter.is_down or not _is_in_view(fighter) or not (fighter.is_dreaming() if lesson == &"dream" else fighter.shows_bolt()):
				continue
			_pupil = fighter
			learned.append(lesson)
			lessons.erase(lesson)
			_hint.text = LESSONS[lesson] % fighter.zombie.title()
			_pointer.point_at(fighter.position + Vector2(0, -300))
			return


## Zombies walk in from outside the screen, where nobody can tap them.
func _is_in_view(fighter: Fighter) -> bool:
	return fighter.position.x > VIEW_EDGE and fighter.position.x < _yard.get_viewport_rect().size.x - VIEW_EDGE


func _send_zombie() -> void:
	var fighter := Fighter.from_zombie(line[_next_zombie], _is_night)
	_next_zombie += 1
	_add(fighter, zombies, -90.0)
	Sound.groan()


func _send_hand() -> void:
	var fighter := _make_guard(_next_hand)
	if fighter.splash > 0.0:
		_hint.text = "Here comes %s!" % fighter.title
		Sound.play("bark")
	_next_hand += 1
	_add(fighter, hands, _yard.get_viewport_rect().size.x + 90.0)


## What the other kinds of battles do in their own way: the title, how many guards
## come, what each of them is like, and what happens once all of them are beaten.
func _headline() -> String:
	return Rival.title(rival)


func _guards() -> int:
	return Rival.hands(rival, wins)


func _make_guard(index: int) -> Fighter:
	return _dressed_guard(Rival.stats(rival, index, wins), index, Rival.is_boss(rival, index, wins))


func _dressed_guard(stats: Dictionary, index: int, is_boss: bool) -> Fighter:
	return Fighter.boss(stats, Rival.ALL[rival]["boss"]) if is_boss else Fighter.farmhand(
		stats, Rival.is_thrower(rival, index), Rival.ALL[rival]["worn"], Outfit.PEOPLE[index % 2])


func _clear() -> void:
	_end(true)


func _add(fighter: Fighter, side: Array[Fighter], x: float) -> void:
	var tall := _yard.get_viewport_rect().size.y
	# Neighbors in the line walk in different lanes, so they don't cover each other.
	var lane := fposmod(side.size() * 0.38 + 0.2, 1.0)
	fighter.position = Vector2(x, tall * lerpf(LANES.x, LANES.y, lane))
	fighter.hit.connect(_hit.bind(fighter))
	side.append(fighter)
	_field.add_child(fighter)
	_show_counts()


func _hit(target: Fighter, by: Fighter) -> void:
	if by.reach > 2.0:
		_throw(by, target)
		return
	_land(by, target)


## Corny's kernels and the guards' tomatoes fly for a moment.
func _throw(by: Fighter, target: Fighter) -> void:
	Sound.play("throw")
	var thrown := Sprite2D.new()
	var crop := &"corn" if by.zombie else by.thrown
	thrown.texture = Sprites.crop_stages(crop)[Plot.Stage.HARVESTED]
	thrown.scale = Vector2.ONE * 0.5 * Sprites.crop_scale(crop)
	thrown.position = by.position + Vector2(0, -110)
	thrown.z_index = 1
	_field.add_child(thrown)
	var goal := target.position + Vector2(0, -90)
	var tween := thrown.create_tween()
	tween.tween_property(thrown, "position", goal, thrown.position.distance_to(goal) / THROW_SPEED)
	tween.parallel().tween_property(thrown, "rotation", TAU, 0.4)
	tween.tween_callback(func() -> void:
		thrown.queue_free()
		if not is_over:
			_land(by, target))


func _land(by: Fighter, target: Fighter) -> void:
	var was_down := target.is_down
	by.dealt += target.take_damage(by.damage * randf_range(1.0 - LUCK, 1.0 + LUCK))
	if by.zombie and target.is_down and not was_down:
		Sound.buzz()
	Sound.play("fall" if target.is_down and not was_down else "hit", 0.15)
	_flash(target.position + Vector2(0, -90))
	if by.zombie:
		match by.zombie.type:
			&"tommy":
				for other in hands:
					if other != target and other.position.distance_to(target.position) < SPLASH_REACH * Fighter.TILE:
						by.dealt += other.take_damage(by.damage * SPLASH)
			&"brutus":
				_push(target)
			&"farmhand":
				var behind: Fighter = null
				for other in hands:
					if other != target and not other.is_down and other.position.distance_to(target.position) < STAB_REACH * Fighter.TILE \
							and (behind == null or other.position.distance_to(target.position) < behind.position.distance_to(target.position)):
						behind = other
				if behind:
					by.dealt += behind.take_damage(by.damage * STAB)
	elif by.splash > 0.0:
		for other in zombies:
			if other != target and other.position.distance_to(target.position) < by.splash * Fighter.TILE:
				by.dealt += other.take_damage(by.damage * SPLASH)
	_show_counts()


func _flash(at: Vector2) -> void:
	var star := Sprite2D.new()
	star.texture = preload("res://assets/sprites/effects/hit_stars.png")
	star.scale = Vector2.ONE * Sprites.SHARP
	star.position = at
	star.z_index = 1
	_field.add_child(star)
	var tween := star.create_tween()
	tween.tween_property(star, "scale", Vector2.ONE * 1.5 * Sprites.SHARP, 0.12)
	tween.tween_property(star, "modulate:a", 0.0, 0.15)
	tween.tween_callback(star.queue_free)


func _push(target: Fighter) -> void:
	var edge := _yard.get_viewport_rect().size.x - 60.0
	var pushed := minf(target.position.x + KNOCK_BACK, maxf(edge, target.position.x))
	create_tween().tween_property(target, "position:x", pushed, 0.15)


## The special move of a charged zombie.
func use_move(by: Fighter) -> void:
	if is_over or by.is_down or not by.is_charged():
		return
	var close: Array[Fighter] = hands.filter(func(hand: Fighter) -> bool:
		return not hand.is_down and hand.position.distance_to(by.position) < MOVE_REACH * Fighter.TILE)
	match by.zombie.type:
		&"shambo":
			for fighter in zombies:
				if not fighter.is_down:
					fighter.wake()
		&"tommy":
			_hurt_all(by, close, BURST)
		&"corny":
			var targets: Array[Fighter] = hands.filter(func(hand: Fighter) -> bool: return not hand.is_down)
			targets.sort_custom(func(a: Fighter, b: Fighter) -> bool:
				return a.position.distance_to(by.position) < b.position.distance_to(by.position))
			for target: Fighter in targets.slice(0, STORM_TARGETS):
				_throw(by, target)
		&"punkin":
			for fighter in zombies:
				fighter.shield = SHIELD_SECONDS
		&"shroomy":
			for hand in close:
				hand.sleep = SLEEP_SECONDS
		&"brutus":
			_hurt_all(by, close, POUND)
			for hand in close:
				_push(hand)
		&"farmhand":
			_hurt_all(by, hands.filter(func(hand: Fighter) -> bool:
				var way := hand.position - by.position
				return not hand.is_down and way.x > -0.5 * Fighter.TILE and way.x < CHARGE_REACH.x * Fighter.TILE \
						and absf(way.y) < CHARGE_REACH.y * Fighter.TILE), CHARGE)
	by.charge = 0.0
	moves_used += 1
	Sound.play("level_up")
	Sound.buzz()
	_ring(by.position)
	_hint.text = "%s!" % ZombieTypes.ALL[by.zombie.type]["move"]
	_show_counts()


func _hurt_all(by: Fighter, targets: Array[Fighter], strength: float) -> void:
	for target in targets:
		by.dealt += target.take_damage(by.damage * strength)
		_flash(target.position + Vector2(0, -90))


## A wave over the ground, as far as a move reaches.
func _ring(at: Vector2) -> void:
	var ring := Line2D.new()
	ring.closed = true
	ring.width = 14.0
	ring.default_color = StarRow.FILL
	for index in 32:
		ring.add_point(Vector2.from_angle(index * TAU / 32) * Vector2(1.0, 0.45) * MOVE_REACH * Fighter.TILE)
	ring.position = at
	ring.scale = Vector2.ONE * 0.2
	_field.add_child(ring)
	var tween := ring.create_tween()
	tween.tween_property(ring, "scale", Vector2.ONE, 0.35)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.35)
	tween.tween_callback(ring.queue_free)


## Wakes the distracted zombie nearest to the finger. Without one there, the
## nearest charged zombie uses its special move.
func _tap(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if _pupil:
		if minf((_pupil.position + Vector2(0, -90)).distance_to(click.position),
				(_pupil.position + Vector2(30, -250)).distance_to(click.position)) > TAP_REACH:
			return
		var pupil := _pupil
		_pupil = null
		_pointer.hide()
		if pupil.is_dreaming():
			_wake(pupil)
		else:
			use_move(pupil)
		return
	var nearest: Fighter = null
	var charged: Fighter = null
	var charged_at := TAP_REACH
	var nearest_at := TAP_REACH
	for fighter in zombies:
		# The body and the thought bubble both count.
		var away := minf((fighter.position + Vector2(0, -90)).distance_to(click.position),
			(fighter.position + Vector2(56, -240)).distance_to(click.position))
		if fighter.is_dreaming() and not fighter.is_down and away < nearest_at:
			nearest = fighter
			nearest_at = away
		elif fighter.is_charged() and not fighter.is_dreaming() and not fighter.is_down and away < charged_at:
			charged = fighter
			charged_at = away
	if nearest:
		_wake(nearest)
	elif charged:
		use_move(charged)


func _wake(fighter: Fighter) -> void:
	fighter.wake()
	Sound.play("wake")
	_hint.text = "%s is back, and angry!" % fighter.zombie.title()


func _standing(side: Array[Fighter]) -> int:
	return side.filter(func(fighter: Fighter) -> bool: return not fighter.is_down).size()


func _show_counts() -> void:
	_counts.text = "Zombies %d     Guards %d" % [
		_standing(zombies) + line.size() - _next_zombie,
		_standing(hands) + _guards() - _next_hand]


func _end(is_won: bool) -> void:
	_pointer.hide()
	is_over = true
	var down: Array[Zombie] = []
	for fighter in zombies:
		if fighter.is_down:
			down.append(fighter.zombie)
	for fighter in zombies if is_won else hands:
		if not fighter.is_down:
			fighter.celebrate()
	Sound.play("win" if is_won else "lose", 0.0)
	_hint.text = "You won!" if is_won else "Back to the farm!"
	await get_tree().create_timer(END_PAUSE).timeout
	finished.emit(is_won, down, hands.size() - _standing(hands))
