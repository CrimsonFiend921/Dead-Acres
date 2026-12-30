class_name Fighter
extends Node2D
## A zombie or a farmhand in an invasion. It walks to the nearest enemy and hits
## it until one of them is down. The invasion tells it when to act.

signal hit(target: Fighter)
signal shield_broke

## Pixels for one tile of reach, and for one second at speed 1.
const TILE := 112.0
const WALK := 120.0
const BAR := Rect2(-46, 14, 92, 14)
const BOLT_Y := -270.0
const FALL_SECONDS := 0.45

## Seconds a distracted zombie dreams if the player doesn't tap it.
const DREAM_SECONDS := 6.0
## Waking one makes it angry for a while.
const ANGER_SECONDS := 3.0
const ANGER := 1.6
## Seconds of fighting until a zombie can use its special move.
const CHARGE_SECONDS := 9.0
const SHIELD := 0.5
const GHOST_EVERY := 3
## The part of thrown things that gets past a shield.
const PAST_SHIELD := 0.35
const SHIELD_PICTURE := preload("res://assets/sprites/effects/shield.png")
const SHIELD_WIDTH := 44.0
## In front of the health bar.
const SHIELD_AT := Vector2(-54, 21)
## How much it takes until it breaks, as a part of the health behind it.
const SHIELD_PART := 0.4
const WEAK_COLOR := Color("6cb8f0")
const SLEEP_TINT := Color(0.8, 0.65, 1.0)

var health := 1.0
var most_health := 1.0
var damage := 1.0
var speed := 1.0
var pause := 1.0
var reach := 1.0
## Part of the damage that gets through.
var armor := 1.0
## Never distracted.
var is_focused := false
## The zombie of the army behind this fighter, or null for a farmhand.
var zombie: Zombie
var is_thrower := false
## What its shield can still take, or 0 without one.
var shield_left := 0.0
## What a farmhand with a long reach throws.
var thrown := &"tomato"
## Only for a boss: the name, and how far hits splash, in tiles.
var title := ""
var splash := 0.0

## Without an enemy it walks back to here.
var waits_at := INF

var is_down := false
## Health it has taken from the other side.
var dealt := 0.0
var dream := 0.0
var anger := 0.0
## From 0 to 1: at 1 a tap lets the zombie use its special move.
var charge := 0.0
## How fast it charges, next to a zombie without a team.
var charge_rate := 1.0
## Seconds left of the pumpkin shield, and of sleeping in a spore cloud.
var shield := 0.0
var sleep := 0.0
## Seconds in which it is too scared to hit hard.
var scare := 0.0
## Seconds in which the cat's hiss makes it hit weaker, and by what part.
var weak := 0.0
var weaker_by := 0.0
## Every so many hits go right through it, or 0.
var misses_every := 0
var _hits_taken := 0

var _sprite := AnimatedSprite2D.new()
var _bubble := Sprite2D.new()
var _bolt := Sprite2D.new()
## The shield at the health bar, or null.
var _lid: Sprite2D
var _hits_in := 0.0
var _hurt: Tween
var _size := 1.0


func _init(character: String, stats: Dictionary, larger := 1.0) -> void:
	health = stats["health"]
	most_health = health
	damage = stats["damage"]
	speed = stats["speed"]
	pause = stats["pause"]
	reach = stats["reach"]
	_size = Stature.in_battle(character) * larger
	_sprite.sprite_frames = Sprites.character(character)
	_sprite.centered = false
	_sprite.offset = -Sprites.FEET
	_sprite.scale = Vector2.ONE * _size
	add_child(_sprite)
	_bubble.texture = preload("res://assets/sprites/menus/thought_bubble.png")
	_bubble.scale = Vector2.ONE * Sprites.SHARP
	_bubble.position = Vector2(56, -250)
	_bubble.hide()
	add_child(_bubble)
	_bolt.texture = preload("res://assets/icons/energy.png")
	_bolt.scale = Vector2.ONE * 84.0 / _bolt.texture.get_height()
	_bolt.hide()
	add_child(_bolt)


static func from_zombie(of: Zombie, at_night: bool) -> Fighter:
	var stats := {"reach": ZombieTypes.ALL[of.type]["reach"]}
	for id in ["health", "damage", "speed", "pause"]:
		stats[id] = of.stat(id)
	if of.type == &"shroomy" and at_night:
		stats["damage"] *= 1.5
	if of.type == &"beamer" and not at_night:
		stats["damage"] *= 1.5
	var fighter := Fighter.new(of.type, stats)
	fighter.zombie = of
	fighter.misses_every = GHOST_EVERY if of.type == &"wisp" else 0
	fighter.armor = 0.67 if of.type == &"punkin" else 1.0
	if not of.meal.is_empty():
		fighter.armor *= ZombieTypes.MEALS[of.meal].get("armor", 1.0)
		fighter.is_focused = ZombieTypes.MEALS[of.meal].has("focus")
	fighter.is_focused = fighter.is_focused or of.type == &"shambo"
	fighter._sprite.self_modulate = of.tint()
	FarmZombie.dress(fighter._sprite, of)
	return fighter


## What its teams give to everyone in the line.
func join(teams: Array[StringName]) -> void:
	most_health *= Teams.effect(teams, "health")
	health = most_health
	damage *= Teams.effect(teams, "damage")
	pause *= Teams.effect(teams, "pause")
	armor *= Teams.effect(teams, "armor")
	charge_rate = Teams.effect(teams, "charge")


## More health from the start, such as from the dog.
func toughen(times: float) -> void:
	most_health *= times
	health *= times


## Hits weaker for a while.
func weaken(seconds: float, by: float) -> void:
	weak = seconds
	weaker_by = by
	queue_redraw()


## Someone who guards the farm, a man or a woman in the clothes of that farm.
static func farmhand(stats: Dictionary, worn: Array, who: StringName) -> Fighter:
	var fighter := Fighter.new(String(who), stats)
	fighter._dress([&"hat_farm"] + worn)
	return fighter


## The one with a colander on the head and a basket of tomatoes, who throws them.
static func thrower(stats: Dictionary) -> Fighter:
	var fighter := Fighter.new("thrower", stats)
	fighter.is_thrower = true
	return fighter


## The neighbor with a bucket on the head, who helps on every farm.
static func bucket_guard(stats: Dictionary) -> Fighter:
	return Fighter.new("guard", stats)


## The owner of the farm: larger, with a name.
static func boss(stats: Dictionary, about: Dictionary) -> Fighter:
	var fighter := Fighter.new(about["drawn"], stats, Stature.BOSS)
	fighter.title = about["title"]
	fighter.splash = about["splash"]
	fighter.thrown = about.get("thrown", &"tomato")
	var name_tag := HudStyle.label(fighter.title, 34)
	HudStyle.outline(name_tag, 12)
	name_tag.position = Vector2(-160, 34)
	name_tag.size.x = 320
	fighter.add_child(name_tag)
	return fighter


func _dress(worn: Array) -> void:
	var outfit := Outfit.new()
	for id: StringName in worn:
		outfit.worn[Outfit.CLOTHES[id]["kind"]] = id
	var clothes := Clothes.new(_sprite)
	_sprite.add_child(clothes)
	clothes.wear(outfit)


## A shield that stops most of what is thrown, until it breaks. Its picture sits at the
## health bar, and nobody has to hold it.
func take_shield() -> void:
	shield_left = most_health * SHIELD_PART
	_lid = Sprite2D.new()
	_lid.texture = SHIELD_PICTURE
	_lid.scale = Vector2.ONE * SHIELD_WIDTH / SHIELD_PICTURE.get_width()
	_lid.position = SHIELD_AT
	add_child(_lid)


func has_shield() -> bool:
	return shield_left > 0.0


## Every hit wears it down, with all of its strength.
func _wear_shield(amount: float) -> void:
	shield_left -= amount
	if has_shield():
		var shake := _lid.create_tween()
		for turn: float in [-0.3, 0.25, -0.12, 0.0]:
			shake.tween_property(_lid, "rotation", turn, 0.05)
		return
	shield_broke.emit()
	_lid.hide()
	var broken := BrokenShield.new(SHIELD_PICTURE, SHIELD_WIDTH)
	broken.position = SHIELD_AT
	add_child(broken)


func is_dreaming() -> bool:
	return dream > 0.0


## Whether it throws things rather than hitting by hand.
func is_far_off() -> bool:
	return reach > 2.0


func is_charged() -> bool:
	return charge >= 1.0


func shows_bolt() -> bool:
	return _bolt.visible


func act(delta: float, enemies: Array[Fighter]) -> void:
	_hits_in -= delta
	anger = maxf(0.0, anger - delta)
	shield = maxf(0.0, shield - delta)
	scare = maxf(0.0, scare - delta)
	if weak > 0.0:
		weak -= delta
		if weak <= 0.0:
			queue_redraw()
	if sleep > 0.0:
		sleep -= delta
		_sprite.modulate = SLEEP_TINT if sleep > 0.0 else Color.WHITE
		_play(&"idle")
		return
	_bolt.visible = is_charged() and not is_dreaming()
	_bolt.position.y = BOLT_Y + sin(Time.get_ticks_msec() / 160.0) * 8.0
	if is_dreaming():
		dream -= delta
		_bubble.position.y = -250.0 + sin(dream * 5.0) * 8.0
		if not is_dreaming():
			_bubble.hide()
		return
	var target := _nearest(enemies)
	if target == null and position.x > waits_at:
		_face(-1.0)
		_play(&"walk")
		position.x -= WALK * delta * 1.5
		return
	if target == null:
		_face(1.0)
		_play(&"idle")
		return
	if zombie:
		charge = minf(1.0, charge + delta / CHARGE_SECONDS * Natures.effect(zombie.nature, "charge") * charge_rate)
	var way := target.position - position
	_face(way.x)
	if way.length() > reach * TILE:
		_play(&"walk")
		position += way.normalized() * minf(speed * WALK * _boost() * delta, way.length())
	elif _hits_in <= 0.0:
		_hits_in = pause / _boost()
		_sprite.play(&"jab" if zombie == null else &"attack")
		hit.emit(target)
	elif not _sprite.is_playing() or _sprite.animation == &"walk":
		_play(&"idle")


## Gets nearer to the fight, before it takes part in it.
func run(way: float) -> void:
	_face(way)
	_play(&"walk")
	position.x += way


## Loses track of the fight and thinks of brains.
func start_dreaming() -> void:
	dream = DREAM_SECONDS
	_bubble.show()
	_play(&"idle")


## The player's tap brings it back, angrier than before.
func wake() -> void:
	dream = 0.0
	anger = ANGER_SECONDS * Natures.effect(zombie.nature, "anger")
	_bubble.hide()


## Returns how much health that cost.
func take_damage(amount: float, is_thrown := false) -> float:
	if is_down:
		return 0.0
	_hits_taken += 1
	if misses_every > 0 and _hits_taken % misses_every == 0:
		return 0.0
	if has_shield():
		var force := amount
		if is_thrown:
			amount *= PAST_SHIELD
		_wear_shield(force)
	amount *= armor * (SHIELD if shield > 0.0 else 1.0)
	var lost := minf(amount, health)
	health -= amount
	queue_redraw()
	if _hurt:
		_hurt.kill()
	modulate = Color(1.0, 0.55, 0.5)
	_hurt = create_tween()
	if health > 0.0:
		_hurt.tween_property(self, "modulate", Color.WHITE, 0.2)
		return lost
	is_down = true
	if _lid:
		_lid.hide()
	_bolt.hide()
	_bubble.hide()
	_sprite.pause()
	_hurt.tween_property(_sprite, "rotation", signf(-_sprite.scale.x) * PI / 2.0, FALL_SECONDS) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_hurt.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.4)
	_hurt.tween_callback(hide)
	return lost


## Gets a part of its health back.
func rest(part: float) -> void:
	health = minf(most_health, health + most_health * part)
	queue_redraw()


func celebrate() -> void:
	_bolt.hide()
	_bubble.hide()
	dream = 0.0
	_play(&"idle")
	var hop := create_tween().set_loops(4)
	hop.tween_property(_sprite, "position:y", -40.0, 0.18).set_ease(Tween.EASE_OUT)
	hop.tween_property(_sprite, "position:y", 0.0, 0.18).set_ease(Tween.EASE_IN)


func _boost() -> float:
	return ANGER if anger > 0.0 else 1.0


func _nearest(enemies: Array[Fighter]) -> Fighter:
	var best: Fighter = null
	for enemy in enemies:
		if not enemy.is_down and (best == null
				or position.distance_squared_to(enemy.position) < position.distance_squared_to(best.position)):
			best = enemy
	return best


func _play(animation: StringName) -> void:
	if _sprite.animation != animation or not _sprite.is_playing():
		_sprite.play(animation)


func _face(way: float) -> void:
	_sprite.scale.x = -_size if way < 0.0 else _size


func _draw() -> void:
	if is_down:
		return
	draw_rect(BAR.grow(4), HudStyle.TEXT)
	draw_rect(Rect2(BAR.position, BAR.size * Vector2(maxf(0.0, health / most_health), 1)),
		HudStyle.GO if zombie else Color("ff7a5c"))
	if weak > 0.0:
		# An arrow that points down, behind the health bar.
		var arrow := PackedVector2Array([Vector2(-6, -14), Vector2(6, -14), Vector2(6, 0), Vector2(15, 0), Vector2(0, 16), Vector2(-15, 0), Vector2(-6, 0)])
		for index in arrow.size():
			arrow[index] += Vector2(BAR.end.x + 24, BAR.get_center().y)
		draw_colored_polygon(arrow, WEAK_COLOR)
		arrow.append(arrow[0])
		draw_polyline(arrow, HudStyle.TEXT, 4.0, true)
