extends Node2D

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform_kiri: AnimatableBody2D = $LeftPlatform
@onready var platform_kanan: AnimatableBody2D = $RightPlatform
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var lever: Area2D = $LeverController

var world_state: bool = true

const LEFT_DIAM := -90.0     
const LEFT_AKTIF := -180.0  
const RIGHT_DIAM := -90.0 
const RIGHT_AKTIF := 0.0    

const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
var defeat_screen: CanvasLayer = null

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	lever.lever_changed.connect(_on_lever_changed)
	world_state = lever.is_right
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 2 — If-Else")
	print("world state sekarang: ", world_state)

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["lever.is_right == True", "lever.is_right == False", "lever.is_right == None"],
	]
	logic_panel.setup(
		"# lever.is_right bernilai True jika lever ke kanan, False jika ke kiri.\n# rotate() memutar platform. Hanya satu platform yang jadi jembatan benar.\nif {BLANK_0}:\n    left_platform.rotate(-180)   \nelse:\n    right_platform.rotate(0)    ",
		opts,
		"level_2_ifelse.py",
		"Pilih kondisi sesuai posisi lever:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var branch := RuleEvaluator.evaluate_level2(choices[0], world_state)
	if branch == "kiri":
		platform_kiri.rotate_to(LEFT_AKTIF)
		platform_kanan.rotate_to(RIGHT_DIAM)
	else:
		platform_kanan.rotate_to(RIGHT_AKTIF)
		platform_kiri.rotate_to(LEFT_DIAM)
	print("[Level2] cabang aktif: ", branch)

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		win_announcement.visible = true
		print("[Level2] MENANG")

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
	
func _on_lever_changed(is_right: bool) -> void:
	world_state = is_right
	print("[Level2] lever -> world_state: ", world_state)
