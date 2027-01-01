extends Node
## How often the game draws, which is most of what the battery pays for. Smooth while
## the player touches the screen or a battle is on, calmer while the farm just lives.
## Drawing less never slows anything down.

const SMOOTH := 60
const CALM := 30
## How long it stays smooth after a touch, for what the touch set off.
const AWAKE_SECONDS := 5.0

var _awake_for := AWAKE_SECONDS


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS


func _input(_event: InputEvent) -> void:
	stay_awake()


func stay_awake() -> void:
	_awake_for = AWAKE_SECONDS


func _process(delta: float) -> void:
	_awake_for = maxf(0.0, _awake_for - delta)
	var wanted := frames_a_second()
	if Engine.max_fps != wanted:
		Engine.max_fps = wanted


func frames_a_second() -> int:
	return SMOOTH if _awake_for > 0.0 and not GameSettings.saves_battery() else CALM
