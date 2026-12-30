class_name EndlessInvasion
extends Invasion
## Wave after wave of guards from all the neighbors, until no zombie stands or the
## player goes home. Every wave is stronger than the one before.

const ID := &"endless"
## Opens after this many wins at the last neighbor's.
const NEEDS := 1
const AFTER := &"bristle"
## The guards of the first wave, and one more every so many waves.
const FIRST_GUARDS := 3
const MORE_EVERY := 2
const MOST_GUARDS := 8
## How strong the first wave is compared with Old Pete's guards, and what each one adds.
const STRENGTH := 2.0
const HEALTH_GROWTH := 1.08
const DAMAGE_GROWTH := 1.06
## The guards of a wave come quickly.
const GUARD_SECONDS := 1.2
## The owner of a farm leads every fifth wave.
const BOSS_EVERY := 5
## Whose guards come, in turns.
const FARMS: Array[StringName] = [&"pete", &"plum", &"bristle"]
const BOSSES: Array[StringName] = [&"plum", &"bristle"]
## The part of their health that zombies get back between two waves.
const REST := 0.25
const REST_SECONDS := 2.4
## Where they wait for the next one, as a part of the screen.
const WAITING_PLACE := 0.45
## What a beaten wave brings: gold for the wave and more for each one before it.
const GOLD := 20
const GOLD_STEP := 10
const XP_STEP := 4
## The first time the player beats wave 10, 20, 30 and so on, there is a prize: brains, and
## as much gold as so many of the best crop are worth, for every ten waves.
const PRIZE_EVERY := 10
const PRIZE_BRAINS := 5
const PRIZE_CROPS := 20

var wave := 1
## The best wave of earlier times.
var best := 0
## The rule of this week, see EndlessWeek.
var rule: Dictionary = {}

## The guards of the waves before this one.
var _guards_before := 0


func _init(marching: Array[Zombie], best_before: int, rule_id: StringName = &"") -> void:
	super(marching, Rival.FIRST, 0)
	rule = EndlessWeek.RULES.get(rule_id, {})
	best = best_before
	_hand_gap = GUARD_SECONDS


static func is_open(records: Records) -> bool:
	return wins_missing(records) == 0


static func wins_missing(records: Records) -> int:
	return maxi(0, NEEDS - records.wins_at(AFTER))


@warning_ignore("integer_division")
static func guards_in(of_wave: int) -> int:
	return mini(FIRST_GUARDS + of_wave / MORE_EVERY, MOST_GUARDS)


static func has_boss(of_wave: int) -> bool:
	return of_wave % BOSS_EVERY == 0


## What this many beaten waves pay together.
static func gold(waves: int) -> int:
	return range(1, waves + 1).reduce(func(sum: int, of_wave: int) -> int: return sum + GOLD + GOLD_STEP * of_wave, 0)


static func xp(waves: int) -> int:
	return range(1, waves + 1).reduce(func(sum: int, of_wave: int) -> int: return sum + XP_STEP * of_wave, 0)


## One brain for the first boss, two for the second, and so on.
@warning_ignore("integer_division")
static func brains(waves: int) -> int:
	var bosses := waves / BOSS_EVERY
	return bosses * (bosses + 1) / 2


## How many prizes the best wave so far has earned.
@warning_ignore("integer_division")
static func prizes(best_wave: int) -> int:
	return best_wave / PRIZE_EVERY


func beaten_waves() -> int:
	return wave - 1


func _headline() -> String:
	return "Endless invasion"


func _guards() -> int:
	return _guards_before + guards_in(wave) + rule.get("guards", 0)


func _make_guard(index: int) -> Fighter:
	var is_boss := has_boss(wave) and index == _guards() - 1
	var is_thrower: bool = not is_boss and (rule.get("throws", false) or Rival.is_thrower(rival, index))
	var stats: Dictionary = (Rival.THROWER if is_thrower else Rival.HAND).duplicate()
	if is_boss:
		@warning_ignore("integer_division")
		var who := BOSSES[(wave / BOSS_EVERY - 1) % BOSSES.size()]
		_show_yard(who)
		var boss: Dictionary = Rival.ALL[who]["boss"]
		stats["health"] *= boss["health"]
		stats["damage"] *= boss["damage"]
		for stat: String in ["speed", "pause", "reach"]:
			stats[stat] = boss[stat]
	stats["health"] *= STRENGTH * HEALTH_GROWTH ** (wave - 1)
	stats["damage"] *= STRENGTH * DAMAGE_GROWTH ** (wave - 1)
	stats["health"] *= rule.get("health", 1.0)
	stats["speed"] *= rule.get("speed", 1.0)
	return _dressed_guard(stats, index, is_boss, is_thrower)


## The next wave comes after a short rest.
func _clear() -> void:
	_guards_before = _guards()
	wave += 1
	Sound.play("gift")
	for fighter in zombies:
		if not fighter.is_down:
			fighter.rest(REST * rule.get("rest", 1.0))
			fighter.waits_at = GROUND.x * WAITING_PLACE
	@warning_ignore("integer_division")
	_show_yard(FARMS[(wave - 1) / BOSS_EVERY % FARMS.size()])
	_hint.text = "Wave %d is coming!" % wave
	_hand_in = REST_SECONDS
	_show_counts()


func _show_yard(of: StringName) -> void:
	rival = of
	_yard.rival = of
	_yard.queue_redraw()


func _show_counts() -> void:
	_counts.text = "Zombies %d     Wave %d     Best %d" % [
		_standing(zombies) + line.size() - _next_zombie, wave, maxi(best, beaten_waves())]
