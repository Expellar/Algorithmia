extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")
@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var gear: Node2D = $GearIndicator
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var spike_zone2: Area2D = $SpikeZone2
@onready var sensen: Control = $SensenGuide


var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

func _ready() -> void:
	MusicManager.play_level()
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_fall_spike)
	spike_zone2.body_entered.connect(_on_fall_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 5 — Loop")
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Masih dengan [b]loop[/b], tapi kali ini lebih menantang.",
		"Tiap putaran gear sekarang [b]90 derajat[/b]. Perhatikan kodenya: [code]gear.rotate_90()[/code].",
		"Hati-hati — beberapa posisi [b]terlihat[/b] benar, tapi jalan tetap terhalang. Jangan tertipu.",
		"Pikirkan baik-baik berapa putaran agar platform [b]benar-benar[/b] bisa dilewati. Good luck!",
	]
	sensen.start_briefing(dialogue)
	
func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["1", "2", "3", "4"],   # how many times it turns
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
		_show_victory()
		UserConfig.mark_cleared(5)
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
	SceneTransition.change_scene("res://scenes/levels/level_6.tscn")
	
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
