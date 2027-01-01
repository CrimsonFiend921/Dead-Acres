extends Node
## Plays the sound effects and the music. It is loaded with the game under the
## name Sound, so any script can call it.
##
## Music: the pieces are assets/music/farm.ogg and invasion.ogg (or
## .mp3). Each needs its credit in credits_panel.gd.

const SOUNDS := "res://assets/sounds/%s.wav"
const MUSIC := "res://assets/music/%s.%s"
const FORMATS: Array[String] = ["ogg", "mp3"]
const VOICES := 8
const FADE_SECONDS := 0.8
const SILENT := -60.0
## When the game closes, the audio gets this many rounds to let go of the music.
const CLOSING_ROUNDS := 3
const LONGEST_CLOSING_MSEC := 1000

var _voices: Array[AudioStreamPlayer] = []
var _next := 0
## For work that happens all at once.
var is_muted := false
var _music := AudioStreamPlayer.new()
var _ambience := AudioStreamPlayer.new()
var _playing := ""
var _fade: Tween


func _ready() -> void:
	# This is the first script to run.
	Phrases.use(GameSettings.language())
	process_mode = PROCESS_MODE_ALWAYS
	for bus: String in ["Effects", "Music"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for index in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"Effects"
		add_child(voice)
		_voices.append(voice)
	_music.bus = &"Music"
	add_child(_music)
	_ambience.bus = &"Effects"
	_ambience.volume_db = -8.0
	add_child(_ambience)
	apply_volumes()
	get_tree().node_added.connect(_listen_to)


## The game closes.
func _exit_tree() -> void:
	Phrases.remove_all()
	if _fade:
		_fade.kill()
	for player: AudioStreamPlayer in [_music, _ambience] + _voices:
		player.stop()
		player.stream = null
	# The audio runs beside the game and lets go of the music when its turn comes,
	# which takes longer on a busy machine.
	var began := Time.get_ticks_msec()
	var rounds := 0
	var last := AudioServer.get_time_since_last_mix()
	while rounds < CLOSING_ROUNDS and Time.get_ticks_msec() - began < LONGEST_CLOSING_MSEC:
		OS.delay_msec(2)
		var now := AudioServer.get_time_since_last_mix()
		if now < last:
			rounds += 1
		last = now


## Uses the volumes from the settings.
func apply_volumes() -> void:
	for bus: String in ["Effects", "Music"]:
		var volume := GameSettings.volume(bus)
		var index := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_mute(index, volume == 0)
		AudioServer.set_bus_volume_linear(index, volume / 100.0)


## A little higher or lower each time, so repeats don't sound stale.
func play(id: String, spread := 0.06) -> void:
	if is_muted:
		return
	var voice := _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = load(SOUNDS % id)
	voice.pitch_scale = randf_range(1.0 - spread, 1.0 + spread)
	voice.play()


## A short vibration, for the moments that count.
func buzz(milliseconds := 25) -> void:
	if GameSettings.vibrates():
		Input.vibrate_handheld(milliseconds)


## Goes on in the background until it is changed, such as rain. Empty for silence.
func play_ambience(id: String) -> void:
	if id.is_empty():
		_ambience.stop()
		return
	var piece: AudioStreamWAV = load(SOUNDS % id).duplicate()
	piece.loop_mode = AudioStreamWAV.LOOP_FORWARD
	piece.loop_end = roundi(piece.get_length() * piece.mix_rate)
	_ambience.stream = piece
	_ambience.play()


func groan() -> void:
	play(["groan", "groan_2", "groan_3"].pick_random(), 0.15)


## Switches to the piece with this name. If there is none, the music goes on.
func play_music(id: String) -> void:
	var piece := _find_music(id)
	if piece == null or id == _playing:
		return
	_playing = id
	if _fade:
		_fade.kill()
	_fade = create_tween()
	if _music.playing:
		_fade.tween_property(_music, "volume_db", SILENT, FADE_SECONDS)
	_fade.tween_callback(func() -> void:
		piece.set("loop", true)
		_music.stream = piece
		_music.volume_db = 0.0
		_music.play())


func _find_music(id: String) -> AudioStream:
	for format in FORMATS:
		var path := MUSIC % [id, format]
		if ResourceLoader.exists(path):
			return load(path)
	return null


## Every button in the game clicks.
func _listen_to(node: Node) -> void:
	if node is BaseButton:
		# It comes by again when it moves to another place on the screen.
		var tap := play.bind("tap")
		if not (node as BaseButton).pressed.is_connected(tap):
			(node as BaseButton).pressed.connect(tap)
