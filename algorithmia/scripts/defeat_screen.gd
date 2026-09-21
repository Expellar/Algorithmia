extends CanvasLayer

signal retry_pressed
signal menu_pressed

@onready var retry_button: Button = $Dimmer/RetryButton
@onready var menu_button: Button = $Dimmer/MenuButton

func _ready() -> void:
	retry_button.pressed.connect(func(): retry_pressed.emit())
	menu_button.pressed.connect(func(): menu_pressed.emit())
