extends CanvasLayer

signal retry_pressed
signal checkpoint_retry_pressed
signal menu_pressed

@onready var retry_button: Button = $Dimmer/RetryButton
@onready var checkpoint_button: Button = $Dimmer/CheckpointButton
@onready var menu_button: Button = $Dimmer/MenuButton
@onready var lose_sfx: AudioStreamPlayer = $LoseSFX

func _ready() -> void:
	retry_button.pressed.connect(func(): retry_pressed.emit())
	checkpoint_button.pressed.connect(func(): checkpoint_retry_pressed.emit())
	menu_button.pressed.connect(func(): menu_pressed.emit())
	checkpoint_button.visible = false
	lose_sfx.play()

# when a checkpoint exists: show checkpoint retry, hide plain retry
# (to prevent players to click restart from start)
func show_checkpoint_option(show: bool) -> void:
	if show:
		checkpoint_button.visible = true
		retry_button.visible = false
	else:
		checkpoint_button.visible = false
		retry_button.visible = true
