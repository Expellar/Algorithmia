extends Node

const CONFIG_PATH := "user://user_config.json"

# struktur data default
var data: Dictionary = {
	"audio": {
		"master": 1.0,
		"music": 1.0,
		"sfx": 1.0,
		"muted": false,
	},
	"video": {
		"resolution_index": 0,
		"fullscreen": false,
	},
	"progress": {
		"cleared_levels": [], #store cleared levels
		"tutorial_seen": false,  
	},
	"research": {
		"uid": "",            # unique id generated once on first run
		"play_seconds": 0.0,  # total play time (while game is open)
	},
}

var temp_checkpoint: Vector2 = Vector2.ZERO
var temp_checkpoint_active: bool = false
var temp_checkpoint_stage: int = 2   # which stage the checkpoint is in (2 or 3)

var _save_timer: float = 0.0   # for periodic play-time saves

const RESOLUTIONS := [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]

func _ready() -> void:
	_load()
	await get_tree().process_frame
	_apply_settings()

# accumulate total play time; save every 30s so it is not lost on close
func _process(delta: float) -> void:
	data["research"]["play_seconds"] += delta
	_save_timer += delta
	if _save_timer >= 30.0:
		_save_timer = 0.0
		_save()

# SAVE / LOAD 
func _load() -> void:
	if not FileAccess.file_exists(CONFIG_PATH):
		_save()   # creates the file if is not yet existed
		_ensure_uid()
		return
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		_merge(parsed)   # combines the data keeping the format
	_ensure_uid()

# generate the UID once if it does not exist yet
func _ensure_uid() -> void:
	if data["research"]["uid"] == "":
		data["research"]["uid"] = _generate_uid()
		_save()

func _generate_uid() -> String:
	var chars := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	var uid := ""
	for i in range(8):
		if i == 4:
			uid += "-"
		uid += chars[randi() % chars.length()]
	return uid

func _save() -> void:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t")) 
	file.close()

# combines the data keeping the format
func _merge(saved: Dictionary) -> void:
	for section in saved:
		if data.has(section) and saved[section] is Dictionary:
			for key in saved[section]:
				data[section][key] = saved[section][key]

func _apply_settings() -> void:
	# audio
	var master_bus := AudioServer.get_bus_index("Master")
	var music_bus := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(data["audio"]["master"]))
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(data["audio"]["music"]))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(data["audio"]["sfx"]))
	AudioServer.set_bus_mute(master_bus, data["audio"]["muted"])

	# video — fullscreen
	if data["video"]["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		# apply saved resolution
		var res_index: int = data["video"]["resolution_index"]
		if res_index >= 0 and res_index < RESOLUTIONS.size():
			var res: Vector2i = RESOLUTIONS[res_index]
			DisplayServer.window_set_size(res)
			var screen_size := DisplayServer.screen_get_size()
			@warning_ignore("integer_division")
			DisplayServer.window_set_position((screen_size - res) / 2)

# SETTINGS API

func set_master_volume(value: float) -> void:
	data["audio"]["master"] = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))
	_save()

func set_music_volume(value: float) -> void:
	data["audio"]["music"] = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
	_save()

func set_sfx_volume(value: float) -> void:
	data["audio"]["sfx"] = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
	_save()

func set_muted(muted: bool) -> void:
	data["audio"]["muted"] = muted
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)
	_save()

func set_resolution_index(index: int) -> void:
	data["video"]["resolution_index"] = index
	_save()

func get_master_volume() -> float:
	return data["audio"]["master"]

func get_music_volume() -> float:
	return data["audio"]["music"]

func get_sfx_volume() -> float:
	return data["audio"]["sfx"]

func get_resolution_index() -> int:
	return data["video"]["resolution_index"]

# RESEARCH API

func get_uid() -> String:
	return data["research"]["uid"]

func get_play_time_string() -> String:
	var total := int(data["research"]["play_seconds"])
	@warning_ignore("integer_division")
	var hours := total / 3600
	@warning_ignore("integer_division")
	var minutes := (total % 3600) / 60
	var seconds := total % 60
	return "%02d:%02d:%02d" % [hours, minutes, seconds]

# PROGRESS API 

func mark_cleared(level: int) -> void:
	var cleared: Array = data["progress"]["cleared_levels"]
	# compared as int to avoid duplicates
	if not _has_level(level):
		cleared.append(level)
		_save()

func is_cleared(level: int) -> bool:
	return _has_level(level)

# Check if level exists in the array
func _has_level(level: int) -> bool:
	for item in data["progress"]["cleared_levels"]:
		if int(item) == level:   # Convert to int when comparing
			return true
	return false

func reset_progress() -> void:
	data["progress"]["cleared_levels"] = []
	_save()

func has_seen_tutorial() -> bool:
	return data["progress"].get("tutorial_seen", false)

func mark_tutorial_seen() -> void:
	data["progress"]["tutorial_seen"] = true
	_save()
