extends Node2D

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform: AnimatableBody2D = $LogicPlatform
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var lever_a: Area2D = $LeverA
@onready var lever_b: Area2D = $LeverB

var state_a: bool = false
var state_b: bool = false

const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
var defeat_screen: CanvasLayer = null

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_fall_spike)
	lever_a.lever_changed.connect(func(is_right): state_a = is_right)
	lever_b.lever_changed.connect(func(is_right): state_b = is_right)

	state_a = lever_a.is_right
	state_b = lever_b.is_right

	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 3 — If-Else (AND)")

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["platform.rotate(-180)", "platform.move_to(500)", "platform.stay()"],
		["platform.rotate(-180)", "platform.move_to(500)", "platform.stay()"],
	]
	logic_panel.setup(
		"# Atur kedua lever agar kondisi terpenuhi,\n# lalu lengkapi aksi untuk membuka jembatan.\nif lever_A.is_right and lever_B.is_left:\n    {BLANK_0}\n    {BLANK_1}",
		opts,
		"level_3_ifelse.py",
		"Cocokkan lever dan lengkapi aksi:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var success := RuleEvaluator.evaluate_level3(choices, state_a, state_b)
	if success:
		platform.open_bridge()
		print("[Level3] benar — jembatan terbuka")
	else:
		print("[Level3] gagal — lever tidak cocok atau aksi salah")

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		win_announcement.visible = true
		print("[Level3] MENANG")

func _on_fall(body: Node) -> void:
	if body.is_in_group("player") and defeat_screen == null:
		_show_defeat()

func _on_fall_spike(body: Node) -> void:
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
