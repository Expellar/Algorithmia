extends Node2D

@onready var terminal_a: Area2D = $TerminalA
@onready var terminal_b: Area2D = $TerminalB
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var gear_a: Node2D = $GearIndicatorA
@onready var gear_b: Node2D = $GearIndicatorB
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var spike_zone_2: Area2D = $SpikeZone2
@onready var spike_zone_3: Area2D = $SpikeZone3


const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
var defeat_screen: CanvasLayer = null

# lacak terminal mana yang sedang dibuka, biar tahu gear mana yang digerakkan
var active_gear: String = ""   # "A" atau "B"

func _ready() -> void:
	terminal_a.terminal_activated.connect(_on_terminal_a)
	terminal_b.terminal_activated.connect(_on_terminal_b)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_spike)
	spike_zone_2.body_entered.connect(_on_spike)
	spike_zone_3.body_entered.connect(_on_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 6 — While Loop")

func _on_terminal_a(_terminal: Node) -> void:
	active_gear = "A"
	_open_panel_for("A")

func _on_terminal_b(_terminal: Node) -> void:
	active_gear = "B"
	_open_panel_for("B")

func _open_panel_for(gear_id: String) -> void:
	var opts: Array = [
		["0", "1", "2"],   # BLANK_0: batas berhenti (energi > ?)
		["1", "2", "3"],   # BLANK_1: pengurangan energi tiap putaran
	]
	logic_panel.setup(
		"# Gear %s punya energi 3.\n# while berjalan SELAMA kondisi benar.\n# Atur batas dan pengurangan agar gear berhenti di posisi tepat.\nwhile gear.energi > {BLANK_0}:\n    gear.rotate_step()\n    gear.energi = gear.energi - {BLANK_1}" % gear_id,
		opts,
		"level_6_while_%s.py" % gear_id.to_lower(),
		"Atur while untuk Gear %s:" % gear_id
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var batas := int(choices[0])
	var pengurangan := int(choices[1])
	if active_gear == "A":
		gear_a.run_while(batas, pengurangan)
	elif active_gear == "B":
		gear_b.run_while(batas, pengurangan)
	print("[Level6] Gear ", active_gear, " → batas=", batas, " pengurangan=", pengurangan)

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		win_announcement.visible = true
		print("[Level6] MENANG")

func _on_spike(body: Node) -> void:
	if body.is_in_group("player") and defeat_screen == null:
		_show_defeat()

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
