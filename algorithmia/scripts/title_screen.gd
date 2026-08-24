extends Control

@onready var start_button: Button = $StartButton
@onready var encyclopedia_button: Button = $EncyclopediaButton
@onready var settings_button: Button = $SettingsButton
@onready var exit_button: Button = $ExitButton

const SETTINGS_SCENE := preload("res://scenes/settings.tscn")

func _ready() -> void:
	start_button.pressed.connect(_on_start_button_pressed)
	encyclopedia_button.pressed.connect(_on_encyclopedia_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels.tscn")

func _on_encyclopedia_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/encyclopedia.tscn")

func _on_settings_button_pressed() -> void:
	var settings := SETTINGS_SCENE.instantiate()
	add_child(settings)

func _on_exit_button_pressed() -> void:
	get_tree().quit()
