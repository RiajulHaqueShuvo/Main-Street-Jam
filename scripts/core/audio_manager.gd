extends Node
## Plays sounds and music, and respects the settings. Autoload name: AudioManager.

const SOUND_NAMES: Array[String] = ["button", "slide", "blocked", "undo", "hint", "coin", "engine", "win"]
const PLAYER_COUNT: int = 5
const MUSIC_VOLUME_DB: float = -14.0

var _sounds: Dictionary[String, AudioStream] = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_player: AudioStreamPlayer = AudioStreamPlayer.new()


func _ready() -> void:
	for sound_name: String in SOUND_NAMES:
		_sounds[sound_name] = load("res://assets/sounds/%s.wav" % sound_name) as AudioStream
	for i: int in PLAYER_COUNT:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	var music: AudioStreamWAV = load("res://assets/sounds/music.wav") as AudioStreamWAV
	music.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music.loop_begin = 0
	music.loop_end = roundi(music.get_length() * music.mix_rate)
	_music_player.stream = music
	_music_player.volume_db = MUSIC_VOLUME_DB
	add_child(_music_player)
	SaveManager.settings_changed.connect(_update_music)
	_update_music()


func play(sound_name: String) -> void:
	if not SaveManager.get_setting("sound") or not _sounds.has(sound_name):
		return
	var player: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % PLAYER_COUNT
	player.stream = _sounds[sound_name]
	player.play()


func vibrate(milliseconds: int) -> void:
	if SaveManager.get_setting("vibration") and OS.has_feature("mobile"):
		Input.vibrate_handheld(milliseconds)


func _update_music() -> void:
	var is_wanted: bool = SaveManager.get_setting("music")
	if is_wanted and not _music_player.playing:
		_music_player.play()
	elif not is_wanted:
		_music_player.stop()
