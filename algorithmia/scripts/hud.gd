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

func _on_left_down() -> void:
	Input.action_press("move_left")

func _on_left_up() -> void:
	Input.action_release("move_left")

func _on_right_down() -> void:
	Input.action_press("move_right")

func _on_right_up() -> void:
	Input.action_release("move_right")

func _on_jump_down() -> void:
	Input.action_press("jump")

func _on_jump_up() -> void:
	Input.action_release("jump")

func _on_interact_pressed() -> void:
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)

func _on_resume() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	pause_menu.queue_free()
	pause_menu = null

func _on_restart() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false           
	get_tree().reload_current_scene()

func _on_title() -> void:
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
