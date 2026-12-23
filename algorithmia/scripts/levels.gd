extends Control

const CONCEPTS := [
	{
		"name": "If-Else",
		"levels": [
			{"name": "Level 1", "number": 1, "path": "res://scenes/levels/level_1.tscn"},
			{"name": "Level 2", "number": 2, "path": "res://scenes/levels/level_2.tscn"},
			{"name": "Level 3", "number": 3, "path": "res://scenes/levels/level_3.tscn"},
		],
	},
	{
		"name": "Loop",
		"levels": [
			{"name": "Level 4", "number": 4, "path": "res://scenes/levels/level_4.tscn"},
			{"name": "Level 5", "number": 5, "path": "res://scenes/levels/level_5.tscn"},
			{"name": "Level 6", "number": 6, "path": "res://scenes/levels/level_6.tscn"},
		],
	},
	{
		"name": "Function",
		"levels": [
			{"name": "Level 7", "number": 7, "path": "res://scenes/levels/level_7.tscn"},
			{"name": "Level 8", "number": 8, "path": "res://scenes/levels/level_8.tscn"},
			{"name": "Level 9", "number": 9, "path": "res://scenes/levels/level_9.tscn"},
		],
	},
	{
		"name": "Combined",
		"levels": [
			{"name": "Level 10", "number": 10, "path": "res://scenes/levels/level_10.tscn"},
		],
	},
]

@onready var concept_row: HBoxContainer = $MainRow/ConceptRow
@onready var level_panel: VBoxContainer = $MainRow/LevelPanel
@onready var level_list: VBoxContainer = $MainRow/LevelPanel/LevelList
@onready var back_button: Button = $MainRow/LevelPanel/BackButton
@onready var to_title_button: Button = $ToTitleButton

var concept_buttons: Array[Button] = []

func _ready() -> void:
	MusicManager.play_menu()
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
	for i in levels.size():
		var level = levels[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(420, 60)
		var level_number: int = level.get("number", 0)
		var path: String = level["path"]

		if _is_level_locked(level_number):
			# locked — previous level not cleared yet
			btn.text = "%s Locked" % level["name"]
			btn.disabled = true
		elif UserConfig.is_cleared(level_number):
			btn.text = "%s  ✓ Cleared" % level["name"]
			btn.pressed.connect(_on_level_selected.bind(path))
		else:
			btn.text = level["name"]
			btn.pressed.connect(_on_level_selected.bind(path))

		level_list.add_child(btn)

# level 1 always open, others need the previous level cleared
func _is_level_locked(level_number: int) -> bool:
	if level_number <= 1:
		return false   # level 1 always unlocked
	return not UserConfig.is_cleared(level_number - 1)   # locked if previous not cleared

func _on_level_selected(path: String) -> void:
	SceneTransition.change_scene(path)

func _show_all_concepts() -> void:
	for btn in concept_buttons:
		btn.visible = true
	level_panel.visible = false
	
func _on_to_title_button() -> void:
	SfxManager.play("button_clicked")
	SceneTransition.change_scene("res://scenes/title_screen.tscn")
