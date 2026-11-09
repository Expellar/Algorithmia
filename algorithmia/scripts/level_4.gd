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
@onready var sensen: Control = $SensenGuide


const NOTCH_ANGLE := 45.0  

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

func _ready() -> void:
	MusicManager.play_level()
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_fall_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 4 — Loop")
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Kerja bagus sejauh ini! Sekarang kita masuk konsep baru: [b]loop[/b] (perulangan).",
		"Loop dipakai saat kamu perlu mengulang perintah yang sama berkali-kali, tanpa menulisnya satu per satu.",
		"Di level ini ada mekanik baru: [b]gear[/b]. Gear harus diputar beberapa kali untuk membentuk jembatan.",
		"Lihat kodenya: [code]for i in range(N):[/code]",
		"[code]range(N)[/code] berarti ulangi perintah sebanyak [b]N[/b] kali. Jadi [code]range(3)[/code] mengulang 3 kali.",
		"Tiap pengulangan, gear berputar 45 derajat. Perhatikan: [code]rotasi = rotasi + 45[/code] menambah rotasi tiap putaran.",
		"Tugasmu: isi angka [b]N[/b] yang tepat agar gear berputar cukup untuk membuka jalan.",
		"Hitung baik-baik ya, terlalu sedikit atau terlalu banyak sama-sama gagal. Good luck!",
	]
	sensen.start_briefing(dialogue)

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["2", "4", "6"],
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
		_show_victory()
		UserConfig.mark_cleared(4)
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
	SceneTransition.change_scene("res://scenes/levels/level_5.tscn")
	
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
