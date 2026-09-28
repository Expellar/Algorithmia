extends Node2D

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var gear: Node2D = $GearIndicator
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var spike_zone2: Area2D = $SpikeZone2

const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
var defeat_screen: CanvasLayer = null

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_fall_spike)
	spike_zone2.body_entered.connect(_on_fall_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 5 — Loop")

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["1", "2", "3", "4"],   # jumlah putaran — benar = 3 (270°)
	]
	logic_panel.setup(
		"# range(N) memutar gear sebanyak N kali (tiap putaran 90 derajat).\n# Hati-hati: sebagian posisi terlihat benar tapi jalan tetap terhalang.\n# Cari jumlah putaran yang membuat platform benar-benar bisa dilewati.\nfor i in range({BLANK_0}):\n    gear.rotate_90()\n",
		opts,
		"level_5_loop.py",
		"Berapa kali gear diputar agar bisa lewat?"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var times := int(choices[0])
	var total := RuleEvaluator.evaluate_level5(times)
	gear.run_loop(times)   
	print("[Level5] ", times, " putaran → ", total, " derajat")

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		win_announcement.visible = true
		print("[Level5] MENANG")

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
