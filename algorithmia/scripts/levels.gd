extends Control

const CONCEPTS := [
	{
		"name": "If-Else",
		"levels": [
			{"name": "Level 1", "path": "res://scenes/levels/level_1.tscn"},
			{"name": "Level 2", "path": "res://scenes/levels/level_2.tscn"},
			{"name": "Level 3", "path": "res://scenes/levels/level_3.tscn"},
		],
	},
	{
		"name": "Loop",
		"levels": [
			{"name": "Level 4", "path": "res://scenes/levels/level_4.tscn"},
			{"name": "Level 5", "path": "res://scenes/levels/level_5.tscn"},
			{"name": "Level 6", "path": "res://scenes/levels/level_6.tscn"},
		],
	},
	{
		"name": "Function",
		"levels": [
			{"name": "Level 7", "path": "res://scenes/levels/level_6.tscn"},
			{"name": "Level 8", "path": "res://scenes/levels/level_7.tscn"},
			{"name": "Level 9", "path": "res://scenes/levels/level_8.tscn"},
		],
	},
	{
		"name": "Combined",
		"levels": [
			{"name": "Level 10", "path": "res://scenes/levels/level_10.tscn"},
			{"name": "Level 11", "path": "res://scenes/levels/level_11.tscn"},
			{"name": "Level 12", "path": "res://scenes/levels/level_12.tscn"},
		],
	},
]

@onready var concept_row: HBoxContainer = $MainRow/ConceptRow
@onready var level_panel: VBoxContainer = $MainRow/LevelPanel
@onready var level_list: VBoxContainer = $MainRow/LevelPanel/LevelList
@onready var back_button: Button = $MainRow/LevelPanel/BackButton

var concept_buttons: Array[Button] = []

func _ready() -> void:
	level_panel.visible = false
	back_button.pressed.connect(_show_all_concepts)
	back_button.text = "← Back"
	_build_concept_cards()

func _build_concept_cards() -> void:
	for i in CONCEPTS.size():
		var btn := Button.new()
		btn.text = CONCEPTS[i]["name"]
		btn.custom_minimum_size = Vector2(250, 320)   
		btn.pressed.connect(_on_concept_selected.bind(i))
		concept_row.add_child(btn)
		concept_buttons.append(btn)

func _on_concept_selected(index: int) -> void:
	for i in concept_buttons.size():
		concept_buttons[i].visible = (i == index)
	level_panel.visible = true
	_build_level_buttons(CONCEPTS[index]["levels"])

func _build_level_buttons(levels: Array) -> void:
	for child in level_list.get_children():
		child.queue_free()
	for level in levels:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(420, 60)   
		var path: String = level["path"]
		if ResourceLoader.exists(path):
			btn.text = level["name"]
			btn.pressed.connect(_on_level_selected.bind(path))
		else:
			btn.text = "%s (belum dibuat)" % level["name"]
			btn.disabled = true
		level_list.add_child(btn)

func _on_level_selected(path: String) -> void:
	get_tree().change_scene_to_file(path)

func _show_all_concepts() -> void:
	for btn in concept_buttons:
		btn.visible = true
	level_panel.visible = false
