extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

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
@onready var sensen: Control = $SensenGuide

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

# tracking which terminal is being opened
var active_gear: String = ""   # "A" atau "B"

func _ready() -> void:
	MusicManager.play_level()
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
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Pada level ini kita akan menggunakan jenis loop yang berbeda: [b]while[/b].",
		"Kalau [code]for[/code] mengulang sejumlah tertentu, [code]while[/code] mengulang [b]selama[/b] kondisinya masih benar dan berhenti saat kondisi tidak lagi benar.",
		"Tiap gear punya [b]energi[/b]. Lihat kodenya: [code]while gear.energi > 0[/code] berarti gear berputar selama energi masih di atas batas.",
		"Tiap putaran, energi berkurang: [code]gear.energi = gear.energi - N[/code].",
		"Kamu atur [b]dua hal[/b]: batas berhenti, dan seberapa banyak energi berkurang tiap putaran.",
		"Hati-hati — kalau energi tidak pernah mencapai batas, gear berputar [b]selamanya[/b]. Pastikan loop bisa berhenti.",
		"Ada [b]dua gear[/b], masing-masing dengan terminalnya sendiri. Atur keduanya. Good luck!",
	]
	sensen._start_briefing(dialogue)
	
func _on_terminal_a(_terminal: Node) -> void:
	active_gear = "A"
	_open_panel_for("A")

func _on_terminal_b(_terminal: Node) -> void:
	active_gear = "B"
	_open_panel_for("B")

func _open_panel_for(gear_id: String) -> void:
	var opts: Array = [
		["0", "1", "2"],   # BLANK_0: limit
		["1", "2", "3"],   # BLANK_1: energy subtraction each rotation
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
		_show_victory()
		UserConfig.mark_cleared(6)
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

func _show_victory() -> void:
	get_tree().paused = true
	hud.visible = false                   
	victory_screen = VICTORY_SCENE.instantiate()
	victory_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(victory_screen)
	victory_screen.next_level_pressed.connect(_on_next_level)
	victory_screen.level_selection_pressed.connect(_on_level_selection)

func _on_next_level() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	SceneTransition.change_scene("res://scenes/levels/level_7.tscn")
	
func _on_level_selection() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	SceneTransition.change_scene("res://scenes/levels.tscn")

func _on_retry() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false          
	get_tree().reload_current_scene()

func _on_menu() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false          
	SceneTransition.change_scene("res://scenes/levels.tscn")
