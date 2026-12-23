extends CanvasLayer

const PAUSE_MENU_SCENE := preload("res://scenes/pause_menu.tscn")
const SETTINGS_SCENE := preload("res://scenes/settings.tscn")

@onready var level_label: Label = $Label

var pause_menu: Control = null  

func _on_pause_pressed() -> void:
	if pause_menu != null:
		return                     
	get_tree().paused = true
	pause_menu = PAUSE_MENU_SCENE.instantiate()
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS   
	add_child(pause_menu)
	pause_menu.resume_pressed.connect(_on_resume)
	pause_menu.restart_pressed.connect(_on_restart)
	pause_menu.settings_pressed.connect(_on_settings)
	pause_menu.title_pressed.connect(_on_title)

func _on_resume() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	pause_menu.queue_free()
	pause_menu = null

func _on_restart() -> void:
	UserConfig.temp_checkpoint_active = false   # restart from the beginning of the level
	SfxManager.play("button_clicked")
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_title() -> void:
	UserConfig.temp_checkpoint_active = false   # leaving to title — clear checkpoint
	SfxManager.play("button_clicked")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")

func _on_settings() -> void:
	SfxManager.play("button_clicked")
	var s := SETTINGS_SCENE.instantiate()
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(s)

func set_level_name(text: String) -> void:
	level_label.text = text
