extends Control

const TUTORIAL_SCENE := preload("res://scenes/tutorial.tscn")

# main navigation buttons
@onready var start_button: Button = $StartButton
@onready var encyclopedia_button: Button = $EncyclopediaButton
@onready var how_to_play_button: Button = $HowToPlayButton
@onready var how_to_play_panel: Panel = $HowToPlayPanel
@onready var htp_close_button: Button = $HowToPlayPanel/CloseButton
@onready var settings_button: Button = $SettingsButton
@onready var info_button: Button = $InfoButton
@onready var exit_button: Button = $ExitButton


# UID display
@onready var uid_label: Label = $UIDLabel
@onready var info_panel: Panel = $InfoPanel
@onready var info_text: RichTextLabel = $InfoPanel/InfoText

const SETTINGS_SCENE := preload("res://scenes/settings.tscn")

func _ready() -> void:
	MusicManager.play_menu()
	uid_label.text = "UID: " + UserConfig.get_uid()
	info_button.pressed.connect(_toggle_info)
	info_panel.visible = false
	how_to_play_button.pressed.connect(_show_how_to_play)
	if not UserConfig.has_seen_tutorial():
		_show_tutorial()

func _toggle_info() -> void:
	SfxManager.play("button_clicked")
	info_panel.visible = not info_panel.visible
	if info_panel.visible:
		_update_info()

func _update_info() -> void:
	var text := "UID: %s\n" % UserConfig.get_uid()
	text += "Time Played: %s\n\n" % UserConfig.get_play_time_string()
	text += "Stage Clear:\n"
	for i in range(1, 11):
		var status := "Cleared" if UserConfig.is_cleared(i) else "-"
		text += "Level %d: %s\n" % [i, status]
	info_text.text = text

func _on_start_button_pressed() -> void:
	SfxManager.play("button_clicked")
	SceneTransition.change_scene("res://scenes/levels.tscn")

func _on_encyclopedia_button_pressed() -> void:
	SfxManager.play("button_clicked")
	SceneTransition.change_scene("res://scenes/encyclopedia.tscn")

func _show_how_to_play() -> void:
	SfxManager.play("button_clicked")
	_show_tutorial()

func _show_tutorial() -> void:
	var tutorial := TUTORIAL_SCENE.instantiate()
	add_child(tutorial)

func _on_settings_button_pressed() -> void:
	SfxManager.play("button_clicked")
	var settings := SETTINGS_SCENE.instantiate()
	add_child(settings)

func _on_exit_button_pressed() -> void:
	SfxManager.play("button_clicked")
	get_tree().quit()
