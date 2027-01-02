extends Node
## Signs the player in with Google Play Games. Add it as the autoload "PlayGames".
##
## Google signs in players who have a Play Games profile by itself when the game starts, so
## this only asks how that went. Everyone else is asked when the game calls sign_in(). The
## game never waits for any of it, and works the same without it.

## The player is signed in or not any more, or an answer arrived.
signal changed
## What came of sign_in().
signal answered(is_signed_in: bool)

const ID_SETTING := "play_games/project_id"
const JAVA_CLASS := "com.crimsonfiend.playgames.SignIn"
const LOOK_SECONDS := 0.25

var is_signed_in := false
## The name in the player's Play Games profile. It can be empty.
var player_name := ""
## Google hasn't answered yet.
var is_busy := false
## Whether Google has answered at least once.
var is_known := false

var _java: Object
var _activity: Object
var _asked := false
var _look_in := 0.0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_process(false)
	if is_set_up() and OS.get_name() == "Android" and Engine.has_singleton("AndroidRuntime"):
		connect_to(JavaClassWrapper.wrap(JAVA_CLASS), Engine.get_singleton("AndroidRuntime").getActivity())


## Whether this build has the number of a project in Play Console.
static func is_set_up() -> bool:
	return String(ProjectSettings.get_setting(ID_SETTING, "0")).to_int() > 0


## Only on Android phones, in a build that is set up.
func is_available() -> bool:
	return _java != null


## The tests put a stand-in here.
func connect_to(java: Object, activity: Object) -> void:
	_java = java
	_activity = activity
	check()


func check() -> void:
	if is_available() and not is_busy:
		_java.check(_activity)
		_wait(false)


func sign_in() -> void:
	if is_available() and not is_busy:
		_java.signIn(_activity)
		_wait(true)


func _wait(asked: bool) -> void:
	is_busy = true
	_asked = asked
	_look_in = LOOK_SECONDS
	set_process(true)
	if asked:
		changed.emit()


func _process(delta: float) -> void:
	_look_in -= delta
	if _look_in > 0.0:
		return
	_look_in = LOOK_SECONDS
	if _java.isBusy():
		return
	set_process(false)
	is_busy = false
	is_known = true
	is_signed_in = _java.isSignedIn()
	player_name = _java.playerName() if is_signed_in else ""
	changed.emit()
	if _asked:
		answered.emit(is_signed_in)


## The player may have signed in or out in the phone's settings meanwhile.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		check()
