extends Node

# all sfx
var sounds := {
	"jump": preload("res://assets/music/bestuploadsever67aryan-jump-sound-531048.mp3"),
	"lever": preload("res://assets/music/soundreality-switch-150130.mp3"),
	"gear": preload("res://assets/music/dragon-studio-ancient-mechanical-gears-487670.mp3"),
	"win": preload("res://assets/music/puyopuyomegafan1234-winner-game-sound-404167.mp3"),
	"lose": preload("res://assets/music/freesound_community-negative_beeps-6008.mp3"),
	"button_clicked": preload("res://assets/music/floraphonic-minimal-pop-click-ui-3-198303.mp3"),
	"player_jump": preload("res://assets/music/bestuploadsever67aryan-jump-sound-531048.mp3"),
	"gear_moving": preload("res://assets/music/dragon-studio-ancient-mechanical-gears-487670.mp3"),
	"lever_toggled": preload("res://assets/music/soundreality-switch-150130.mp3"),
	"trampoline": preload("res://assets/music/humordome-boing-boing-bounce-454474.mp3")
}

# pool AudioStreamPlayer to allow multiple SFX to play at the same time
var players: Array[AudioStreamPlayer] = []
const POOL_SIZE := 8

func _ready() -> void:
	for i in POOL_SIZE:
		var sfx := AudioStreamPlayer.new()
		sfx.bus = "SFX"
		add_child(sfx)
		players.append(sfx)

func play(sound_name: String) -> void:
	if not sounds.has(sound_name):
		return
	# find an idle player
	for sfx in players:
		if not sfx.playing:
			sfx.stream = sounds[sound_name]
			sfx.play()
			return
	# if all players busy will reuse the first one
	players[0].stream = sounds[sound_name]
	players[0].play()
