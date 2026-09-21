extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform: AnimatableBody2D = $LogicPlatform
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone

var defeat_screen: CanvasLayer = null
var world_state: bool = true

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	fall_zone.body_entered.connect(_on_fall)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 1 — If-Else")

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["button.is_pressed == True", "button.is_pressed == False", "10 > 50"],
	]
	logic_panel.setup(
		"# move_to() menggerakkan platform ke posisi tertentu.\n# target_y kecil = naik, target_y besar = turun.\ndef update_platform(lever, platform):\n    if {BLANK_0}:\n        platform.move_to(target_y=200)   \n    else:\n        platform.move_to(target_y=54)   ",
		opts,
		"level_1_ifelse.py",
		"Pilih kondisi yang benar:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var target_y := RuleEvaluator.evaluate(choices[0], world_state)
	platform.move_to(target_y)
	print("[Level1] platform -> y=", target_y)
	
func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		win_announcement.visible = true
		print("[Level1] MENANG")

func _on_fall(body: Node) -> void:
	if body.is_in_group("player") and defeat_screen == null:
		_show_defeat()

func _show_defeat() -> void:
	get_tree().paused = true
	hud.visible = false                   
	defeat_screen = DEFEAT_SCENE.instantiate()
	defeat_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(defeat_screen)
	defeat_screen.retry_pressed.connect(_on_retry)
	defeat_screen.menu_pressed.connect(_on_menu)

func _on_retry() -> void:
	get_tree().paused = false          
	get_tree().reload_current_scene()

func _on_menu() -> void:
	get_tree().paused = false          
	get_tree().change_scene_to_file("res://scenes/levels.tscn")
