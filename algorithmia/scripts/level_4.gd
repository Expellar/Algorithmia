extends Node2D

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var gear: Node2D = $GearIndicator
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone

const NOTCH_ANGLE := 45.0  

const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
var defeat_screen: CanvasLayer = null

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_fall_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 4 — Loop")

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["2", "4", "6"],   # jumlah pengulangan — sesuaikan yang benar dengan desainmu
	]
	logic_panel.setup(
		"# range(N) mengulang perintah sebanyak N kali.\n# Tiap ulangan, rotasi bertambah 45 derajat.\n# Isi angka agar gear berputar cukup untuk membentuk jembatan.\nrotasi = 0\nfor i in range({BLANK_0}):\n    rotasi = rotasi + 45\n",
		opts,
		"level_4_loop.py",
		"Berapa kali harus diulang?"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var times := int(choices[0])
	var total_rotation := RuleEvaluator.evaluate_level4(times, NOTCH_ANGLE)
	gear.run_loop(times)
	print("[Level4] ", times, " kali → total rotasi: ", total_rotation)

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		win_announcement.visible = true
		print("[Level4] MENANG")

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
