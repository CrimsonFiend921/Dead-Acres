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
const TAP_HINT := "Tap zombies that dream of brains or have a bolt!"
## How long the battle greets a team before it says what to do.
const TEAM_SECONDS := 4.0
const BITE := 4.0
const BIG_POP := 1.2
const AMBUSH := 2.0
const DAZZLE_SECONDS := 2.0
const SCARE_SECONDS := 6.0
const SCARED := 0.5
## Parts of the health that Spring rain gives back, and of the harm that heals with every hit.
const RAIN := 0.25
const FRESH := 0.5
const STORM_TARGETS := 4
const SHIELD_SECONDS := 5.0
const SLEEP_SECONDS := 3.0
const KNOCK_BACK := 80.0
const THROW_SPEED := 900.0
## The ground they fight on, which has the size of a phone held upright. With the
## phone on its side it is in the middle of the screen, so a fight goes the same
## way however the phone is held.
const GROUND := Vector2(1080, 1920)
const LANES := Vector2(0.52, 0.8)
const SIDE_LANE := 0.47
const SIDE_SCALE := 0.8
## How far beside the ground they wait for their turn.
const BESIDE := 90.0
const HURRY := 620.0
const END_PAUSE := 1.6
## How fast a battle goes after a tap on the speed button.
const FAST := 2
const NIGHT_COLOR := Color(0.26, 0.42, 0.62)

## What a special move sounds like. The moves that hit are not listed.
const MOVE_SOUNDS: Dictionary[StringName, String] = {
	&"shroomy": "move_trick", &"beamer": "move_trick", &"wisp": "move_trick",
	&"shambo": "move_help", &"punkin": "move_help", &"sprig": "move_help",
}

## Things the battle stops for once, until the player does them.
const LESSONS: Dictionary[StringName, String] = {
	&"dream": "%s is dreaming of brains and stopped fighting.\nTap it to wake it!",
	&"bolt": "%s is charged up!\nTap it to use its special move.",
}

var line: Array[Zombie] = []
## The teams that are complete in it.
var teams: Array[StringName] = []
## Lessons still to teach, and those the player has done here.
var lessons: Array[StringName] = []
var learned: Array[StringName] = []
## Whose farm this is, and how often it was beaten before.
var rival := Rival.FIRST
var wins := 0
## How much stronger the player made it, see Rival.RANKS.
var rank := 0
var zombies: Array[Fighter] = []
var hands: Array[Fighter] = []
var is_over := false
## Who comes along, see Pets.team().
var pets: Array[Dictionary] = []
var companions: Array[PetFighter] = []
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
var _top := VBoxContainer.new()
var _buttons := HBoxContainer.new()
var _counts := HudStyle.label("", 44)
var _hint := Message.new()
var _is_night := Daylight.is_night()


func _init(marching: Array[Zombie], on_farm: StringName, won_before: int, at_rank := 0) -> void:
	layer = 5
	line = marching
	teams = Teams.in_line(line)
	rival = on_farm
	wins = won_before
	rank = at_rank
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
	_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := HudStyle.label(_headline(), 60)
	for text: Label in [title, _counts]:
		HudStyle.outline(text, 18)
	_top.add_child(title)
	_top.add_child(_counts)
	add_child(_top)
	add_child(_hint)
	add_child(_pointer)
	_hint.stays = true
	_hint.text = TAP_HINT
	if not teams.is_empty():
		var greeting := "%s! %s." % [Teams.ALL[teams[-1]]["title"], Teams.ALL[teams[-1]]["text"]]
		_hint.text = greeting
		create_tween().tween_callback(func() -> void:
			if _hint.text == greeting:
				_hint.text = TAP_HINT).set_delay(TEAM_SECONDS)
	var retreat := HudStyle.button("Retreat", Vector2(280, 96), 38, HudStyle.CARD)
	retreat.icon = preload("res://assets/sprites/stall/round_stop.png")
	retreat.add_theme_constant_override("icon_max_width", 64)
	retreat.pressed.connect(retreat_now)
	var speed := HudStyle.button("", Vector2(180, 96), 38, HudStyle.CARD)
	speed.pressed.connect(func() -> void:
		is_fast = not is_fast
		_show_speed(speed))
	_show_speed(speed)
	_buttons.add_theme_constant_override("separation", 24)
	_buttons.add_child(retreat)
	_buttons.add_child(speed)
	add_child(_buttons)
	_yard.resized.connect(_fit_screen)
	_fit_screen()
	Sound.play_music("invasion")
	for about in pets:
		_send_pet(about)
	for index in HANDS_AT_START:
		_send_hand()
	_show_counts()


## Also while the phone turns: only the ground moves, everyone on it stays put.
func _fit_screen() -> void:
	var is_wide := Shape.is_wide(self)
	var screen := get_viewport().get_visible_rect().size
	var lane := SIDE_LANE if is_wide else LANES.x
	_field.scale = Vector2.ONE * (SIDE_SCALE if is_wide else 1.0)
	_field.position = Vector2(screen.x / 2.0, screen.y * lane) - Vector2(GROUND.x / 2.0, GROUND.y * LANES.x) * _field.scale
	if not is_wide:
		for fighter in zombies + hands:
			fighter.position.x = clampf(fighter.position.x, -BESIDE, GROUND.x + BESIDE)
	_top.offset_top = 24 if is_wide else 70
	_buttons.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT if is_wide else Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	_buttons.position += Vector2(32 + Shape.insets(self).x, -32) if is_wide else Vector2(0, -40)
	_hint.sit_above(40 if is_wide else 150)
	if _pupil:
		_pointer.point_at(_field.transform * (_pupil.position + Vector2(0, -300)))


func _process(delta: float) -> void:
	Pace.stay_awake()
	for round in FAST if is_fast else 1:
		step(minf(delta, 0.1))


func _show_speed(button: Button) -> void:
	button.text = "%dx" % (FAST if is_fast else 1)
	button.icon = preload("res://assets/sprites/stall/round_faster.png")
	button.add_theme_constant_override("icon_max_width", 64)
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
		if not fighter.is_down and not _hurries(fighter, delta):
			if not fighter.is_dreaming() and not fighter.is_focused and fighter.anger <= 0.0 \
					and _is_in_view(fighter) and randf() < DREAM_CHANCE * delta * Natures.effect(fighter.zombie.nature, "dreams"):
				fighter.start_dreaming()
			fighter.act(delta, hands)
	for fighter in hands:
		if not fighter.is_down and not _hurries(fighter, delta):
			fighter.act(delta, zombies)
	for pet in companions:
		pet.act(delta, _in_view(hands))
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
			_pointer.point_at(_field.transform * (fighter.position + Vector2(0, -300)))
			return


## Zombies walk in from outside the screen, where nobody can tap them.
func _is_in_view(fighter: Fighter) -> bool:
	return fighter.position.x > VIEW_EDGE and fighter.position.x < GROUND.x - VIEW_EDGE


## On a wide screen the way to the fight is longer, so they run the first part.
func _hurries(fighter: Fighter, delta: float) -> bool:
	if fighter.position.x < -BESIDE:
		fighter.run(minf(HURRY * delta, -BESIDE - fighter.position.x))
	elif fighter.position.x > GROUND.x + BESIDE:
		fighter.run(maxf(-HURRY * delta, GROUND.x + BESIDE - fighter.position.x))
	else:
		return false
	return true


## Pets leave those alone who are still on their way in.
func _in_view(side: Array[Fighter]) -> Array[Fighter]:
	return side.filter(func(fighter: Fighter) -> bool: return not fighter.is_down and _is_in_view(fighter))


func _send_pet(about: Dictionary) -> void:
	var pet := PetFighter.new(about)
	pet.position = Vector2(-BESIDE, GROUND.y * lerpf(LANES.x, LANES.y, 0.95 if about["kind"] == Pets.DOG else 0.05))
	pet.bit.connect(_pet_hit.bind(pet))
	pet.called.connect(_pet_calls.bind(pet))
	companions.append(pet)
	_field.add_child(pet)


## What a usual hit of the line does. A pet keeps up with the zombies it goes with.
func _usual_hit() -> float:
	return line.reduce(func(sum: float, zombie: Zombie) -> float: return sum + zombie.stat("damage"), 0.0) / maxi(1, line.size())


func _pet_hit(target: Fighter, pet: PetFighter) -> void:
	if is_over:
		return
	target.take_damage(pet.harm(_usual_hit()))
	Sound.play("fall" if target.is_down else "hit", 0.15)
	_flash(target.position + Vector2(0, -60))
	_show_counts()


func _pet_calls(pet: PetFighter) -> void:
	if is_over:
		return
	if pet.kind == Pets.DOG:
		Sound.play("bark")
		return
	Sound.play("hiss")
	_ring(pet.position)
	for guard in hands:
		if not guard.is_down and guard.position.distance_to(pet.position) < PetFighter.HISS_REACH:
			guard.weaken(PetFighter.WEAK_SECONDS, Pets.at_level(Pets.WEAKER, pet.level))


func _send_zombie() -> void:
	var fighter := Fighter.from_zombie(line[_next_zombie], _is_night)
	fighter.join(teams)
	for about in pets:
		if about["kind"] == Pets.DOG:
			fighter.toughen(1.0 + Pets.at_level(Pets.HEALTH, about["level"]))
	_next_zombie += 1
	_add(fighter, zombies, minf(0.0, _on_ground(Vector2.ZERO).x) - BESIDE)
	Sound.groan()


func _send_hand() -> void:
	var fighter := _make_guard(_next_hand)
	if fighter.splash > 0.0:
		_hint.text = "Here comes %s!" % fighter.title
		Sound.play("boss")
	_next_hand += 1
	_add(fighter, hands, maxf(GROUND.x, _on_ground(get_viewport().get_visible_rect().size).x) + BESIDE)


## A place on the screen, on the ground they fight on.
func _on_ground(at: Vector2) -> Vector2:
	return _field.transform.affine_inverse() * at


## What the other kinds of battles do in their own way: the title, how many guards
## come, what each of them is like, and what happens once all of them are beaten.
func _headline() -> String:
	return Rival.title(rival) if rank == 0 else "%s, rank %d" % [Rival.title(rival), rank]


func _guards() -> int:
	return Rival.hands(rival, wins)


func _make_guard(index: int) -> Fighter:
	return _dressed_guard(Rival.stats(rival, index, wins, rank), index, Rival.is_boss(rival, index, wins), Rival.is_thrower(rival, index))


func _dressed_guard(stats: Dictionary, index: int, is_boss: bool, throws: bool) -> Fighter:
	var is_thrower := not is_boss and throws
	var guard: Fighter
	if is_boss:
		guard = Fighter.boss(stats, Rival.ALL[rival]["boss"])
	elif is_thrower:
		guard = Fighter.thrower(stats)
	elif index % 2 == 0:
		guard = Fighter.bucket_guard(stats)
	else:
		guard = Fighter.farmhand(stats, Rival.ALL[rival]["worn"], Outfit.PEOPLE[index % 2])
	if Rival.ALL[rival].has("shields") and not is_thrower:
		guard.take_shield()
	return guard


func _clear() -> void:
	_end(true)


func _add(fighter: Fighter, side: Array[Fighter], x: float) -> void:
	# Neighbors in the line walk in different lanes, so they don't cover each other.
	var lane := fposmod(side.size() * 0.38 + 0.2, 1.0)
	fighter.position = Vector2(x, GROUND.y * lerpf(LANES.x, LANES.y, lane))
	fighter.hit.connect(_hit.bind(fighter))
	fighter.shield_broke.connect(Sound.play.bind("shield"))
	side.append(fighter)
	_field.add_child(fighter)
	_show_counts()


func _hit(target: Fighter, by: Fighter) -> void:
	if by.is_far_off():
		_throw(by, target)
		if by.zombie and by.zombie.type == &"cobb":
			var others: Array[Fighter] = hands.filter(func(hand: Fighter) -> bool:
				return hand != target and not hand.is_down and hand.position.distance_to(by.position) < by.reach * Fighter.TILE)
			if not others.is_empty():
				_throw(by, others[0])
		return
	_land(by, target)


## Corny's kernels and the guards' tomatoes fly for a moment.
func _throw(by: Fighter, target: Fighter) -> void:
	Sound.play("throw")
	var thrown := Sprite2D.new()
	var crop := &"corn" if by.zombie else by.thrown
	thrown.texture = Sprites.crop(crop)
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
	var ambush := AMBUSH if by.zombie and by.zombie.type == &"rooty" and target.health == target.most_health else 1.0
	var scared := SCARED if by.scare > 0.0 else 1.0
	if by.weak > 0.0:
		scared *= 1.0 - by.weaker_by
	by.dealt += target.take_damage(by.damage * ambush * scared * randf_range(1.0 - LUCK, 1.0 + LUCK), by.is_far_off())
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
			&"sprig":
				var hurt: Array[Fighter] = zombies.filter(func(other: Fighter) -> bool: return not other.is_down)
				hurt.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.health / a.most_health < b.health / b.most_health)
				if not hurt.is_empty():
					hurt[0].rest(by.damage * FRESH / hurt[0].most_health)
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
	var edge := GROUND.x - 60.0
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
		&"sprig":
			for fighter in zombies:
				if not fighter.is_down:
					fighter.rest(RAIN)
		&"rooty":
			var toughest: Array[Fighter] = hands.filter(func(hand: Fighter) -> bool: return not hand.is_down)
			toughest.sort_custom(func(a: Fighter, b: Fighter) -> bool: return a.health > b.health)
			_hurt_all(by, toughest.slice(0, 1), BITE)
		&"cobb":
			_hurt_all(by, hands.filter(func(hand: Fighter) -> bool: return not hand.is_down), BIG_POP)
		&"beamer":
			for hand in hands:
				if not hand.is_down:
					hand.sleep = DAZZLE_SECONDS
		&"wisp":
			for hand in hands:
				hand.scare = SCARE_SECONDS
	by.charge = 0.0
	moves_used += 1
	Sound.play(MOVE_SOUNDS.get(by.zombie.type, "move_hit"))
	Sound.buzz()
	_ring(by.position)
	_hint.text = "%s!" % ZombieTypes.ALL[by.zombie.type]["move"]
	_show_counts()


func _hurt_all(by: Fighter, targets: Array[Fighter], strength: float) -> void:
	for target in targets:
		by.dealt += target.take_damage(by.damage * strength, by.is_far_off())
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
	var finger := _on_ground(click.position)
	if _pupil:
		if minf((_pupil.position + Vector2(0, -90)).distance_to(finger),
				(_pupil.position + Vector2(30, -250)).distance_to(finger)) > TAP_REACH:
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
		var away := minf((fighter.position + Vector2(0, -90)).distance_to(finger),
			(fighter.position + Vector2(56, -240)).distance_to(finger))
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
	for pet in companions:
		if is_won:
			pet.celebrate()
	Sound.play("win" if is_won else "lose", 0.0)
	_hint.text = "You won!" if is_won else "Back to the farm!"
	await get_tree().create_timer(END_PAUSE).timeout
	finished.emit(is_won, down, hands.size() - _standing(hands))
