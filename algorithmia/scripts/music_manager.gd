extends Node

@onready var player: AudioStreamPlayer = AudioStreamPlayer.new()

var menu_music: AudioStream = preload("res://assets/music/alex-morgan-game-level-pixel-quest-loop-578505.mp3")
var level_music: AudioStream = preload("res://assets/music/cyberwave-orchestra-puzzle-game-loop-bright-casual-video-game-music-249201.mp3")

var current_track: String = ""   # keep track of which track is playing currently

func _ready() -> void:
	add_child(player)
	player.bus = "Music"   # route ke bus Music (biar kena slider volume)
	player.finished.connect(_on_finished)

func play_level() -> void:
	if current_track == "level":
		return
	current_track = "level"
	_reset_volume()          # pastikan volume normal
	player.stream = level_music
	player.play()

func play_menu() -> void:
	if current_track == "menu":
		return
	current_track = "menu"
	_reset_volume()
	player.stream = menu_music
	player.play()

func stop_music() -> void:
	current_track = ""
	player.stop()

# loop: putar ulang saat selesai
func _on_finished() -> void:
	player.play()

func fade_out(duration: float = 1.0) -> void:
	# redupkan musik perlahan ke senyap
	var tween := create_tween()
	tween.tween_property(player, "volume_db", -40.0, duration)   # -40 = nyaris senyap
	await tween.finished
	player.stop()
	current_track = ""

# kembalikan volume normal (dipanggil saat musik baru mulai)
func _reset_volume() -> void:
	player.volume_db = 0.0
