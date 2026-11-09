extends CanvasLayer

signal next_level_pressed
signal level_selection_pressed

@onready var title_label: Label = $Dimmer/VictoryTitle
@onready var next_level_button: Button = $Dimmer/NextLevelButton
@onready var level_selection_button: Button = $Dimmer/LevelSelectionButton
@onready var win_sfx: AudioStreamPlayer = $WinSFX

func _ready() -> void:
	next_level_button.pressed.connect(func(): next_level_pressed.emit())
	level_selection_button.pressed.connect(func(): level_selection_pressed.emit())
	win_sfx.play()

func set_game_complete() -> void:
	title_label.text = "Congratulations you have completed the game!"
	next_level_button.visible = false
	level_selection_button.text = "Back to Title"
