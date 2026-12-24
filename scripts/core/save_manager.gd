extends Node
## Keeps the player's progress and settings in one file on the phone.
## Autoload name: SaveManager.

signal coins_changed(coins: int)
signal settings_changed

const SAVE_VERSION: int = 1
const SETTING_NAMES: Array[String] = ["sound", "music", "vibration"]
const MAX_COINS: int = 999999

## Tests use another file, so they never touch real progress.
var save_path: String = "user://save.json"

var coins: int = 0
var highest_unlocked_level: int = 1
## Level number to {"stars", "best_moves", "free_hint_used"}.
var _levels: Dictionary[int, Dictionary] = {}
var _settings: Dictionary[String, bool] = {}


func _ready() -> void:
	load_game()


func load_game() -> void:
	_set_defaults()
	# The main file first, then the copy of the previous one.
	for path: String in [save_path, save_path + ".bak"]:
		var content: Variant = _read(path)
		if content is Dictionary:
			_apply(content)
			break
	coins_changed.emit(coins)
	settings_changed.emit()


## Writes a new file first and only then replaces the old one. If the phone
## switches off half-way, at least one complete file is left.
func save_game() -> bool:
	var levels: Dictionary = {}
	for number: int in _levels:
		levels[str(number)] = _levels[number]
	var text: String = JSON.stringify({
		"save_version": SAVE_VERSION,
		"highest_unlocked_level": highest_unlocked_level,
		"coins": coins,
		"levels": levels,
		"settings": _settings,
	}, "\t")
	var new_path: String = save_path + ".tmp"
	var file: FileAccess = FileAccess.open(new_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(text)
	file.close()
	if not _read(new_path) is Dictionary:
		push_warning("Could not save: the new file is not readable.")
		return false
	# Never replace a good backup with a damaged main file.
	if _read(save_path) is Dictionary:
		DirAccess.copy_absolute(save_path, save_path + ".bak")
	var error: Error = DirAccess.rename_absolute(new_path, save_path)
	if error != OK:
		push_warning("Could not save: %s" % error_string(error))
	return error == OK


func is_unlocked(level_number: int) -> bool:
	return level_number >= 1 and level_number <= highest_unlocked_level


func stars_of(level_number: int) -> int:
	return _levels.get(level_number, {}).get("stars", 0)


## Returns 0 when the level was never finished.
func best_moves_of(level_number: int) -> int:
	return _levels.get(level_number, {}).get("best_moves", 0)


## Stores a finished level and returns the number of coins earned.
func complete_level(level_number: int, moves: int, stars: int) -> int:
	var record: Dictionary = _record(level_number)
	var earned: int = 0
	if record["stars"] == 0:
		earned += ScoreRules.COINS_FIRST_FINISH
	if stars == 3 and record["stars"] < 3:
		earned += ScoreRules.COINS_FIRST_THREE_STARS
	record["stars"] = maxi(record["stars"], stars)
	record["best_moves"] = moves if record["best_moves"] == 0 else mini(record["best_moves"], moves)
	highest_unlocked_level = clampi(level_number + 1, highest_unlocked_level, LevelLoader.LEVEL_COUNT)
	coins = mini(coins + earned, MAX_COINS)
	save_game()
	coins_changed.emit(coins)
	return earned


func hint_price(level_number: int) -> int:
	return ScoreRules.HINT_PRICE if _levels.get(level_number, {}).get("free_hint_used", false) else 0


## Pays for one hint. Returns false when there are not enough coins.
func pay_for_hint(level_number: int) -> bool:
	var price: int = hint_price(level_number)
	if coins < price:
		return false
	coins -= price
	_record(level_number)["free_hint_used"] = true
	save_game()
	coins_changed.emit(coins)
	return true


func get_setting(setting: String) -> bool:
	return _settings.get(setting, true)


func set_setting(setting: String, value: bool) -> void:
	_settings[setting] = value
	save_game()
	settings_changed.emit()


## Forgets levels and coins. Sound and other settings stay.
func reset_progress() -> void:
	coins = 0
	highest_unlocked_level = 1
	_levels.clear()
	save_game()
	# Also replace the backup, or old progress could come back.
	DirAccess.copy_absolute(save_path, save_path + ".bak")
	coins_changed.emit(coins)


func _record(level_number: int) -> Dictionary:
	if not _levels.has(level_number):
		_levels[level_number] = {"stars": 0, "best_moves": 0, "free_hint_used": false}
	return _levels[level_number]


func _set_defaults() -> void:
	coins = 0
	highest_unlocked_level = 1
	_levels.clear()
	for setting: String in SETTING_NAMES:
		_settings[setting] = true


func _read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return json.data


## Takes only values that make sense. Anything else keeps its default.
func _apply(content: Dictionary) -> void:
	coins = _whole(content.get("coins"), 0, MAX_COINS, 0)
	highest_unlocked_level = _whole(content.get("highest_unlocked_level"), 1, LevelLoader.LEVEL_COUNT, 1)
	if content.get("levels") is Dictionary:
		for number: String in content["levels"]:
			var saved: Variant = content["levels"][number]
			if saved is Dictionary and number.is_valid_int() and int(number) >= 1 and int(number) <= LevelLoader.LEVEL_COUNT:
				var record: Dictionary = _record(int(number))
				record["stars"] = _whole(saved.get("stars"), 0, 3, 0)
				record["best_moves"] = _whole(saved.get("best_moves"), 0, 99999, 0)
				record["free_hint_used"] = saved.get("free_hint_used") is bool and saved["free_hint_used"]
	if content.get("settings") is Dictionary:
		for setting: String in SETTING_NAMES:
			if content["settings"].get(setting) is bool:
				_settings[setting] = content["settings"][setting]


func _whole(value: Variant, lowest: int, highest: int, fallback: int) -> int:
	return clampi(int(value), lowest, highest) if LevelValidator.is_whole(value) else fallback
