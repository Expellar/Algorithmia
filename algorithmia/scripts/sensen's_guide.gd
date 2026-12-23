extends Control

signal briefing_finished

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var name_label: Label = $PanelContainer/VBoxContainer/Label
@onready var text_label: RichTextLabel = $PanelContainer/VBoxContainer/RichTextLabel

var lines: Array[String] = []
var current_line: int = 0
var is_active: bool = false

func _ready() -> void:
	visible = false
	name_label.text = "Sensen"
	anim.play("idle")

func _start_briefing(dialogue_lines: Array[String]) -> void:
	if dialogue_lines.is_empty():
		return
	lines = dialogue_lines
	current_line = 0
	is_active = true
	visible = true
	get_tree().call_group("player", "set_input_enabled", false)
	_show_line()

func _show_line() -> void:
	if current_line < lines.size():
		text_label.text = lines[current_line]
	else:
		_finish()

func _finish() -> void:
	is_active = false
	visible = false
	get_tree().call_group("player", "set_input_enabled", true)
	briefing_finished.emit()

func _input(event: InputEvent) -> void:
	if not is_active:
		return
	if event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()   # cegah klik tembus ke game
		current_line += 1
		_show_line()
