extends Control

signal resume_pressed
signal restart_pressed
signal settings_pressed
signal title_pressed

@onready var resume_button: Button = $Resume
@onready var restart_button: Button = $Restart
@onready var settings_button: Button = $Settings
@onready var title_button: Button = $BackToTitle

func _ready() -> void:
	resume_button.pressed.connect(func(): resume_pressed.emit())
	restart_button.pressed.connect(func(): restart_pressed.emit())
	settings_button.pressed.connect(func(): settings_pressed.emit())
	title_button.pressed.connect(func(): title_pressed.emit())
	
