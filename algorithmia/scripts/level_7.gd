extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var spike_layer: TileMapLayer = $SpikeLayer
@onready var platform_layer: TileMapLayer = $Changeable
@onready var sensen: Control = $SensenGuide

const SOURCE_ID := 0
const SPIKE_COORDS := Vector2i(8, 3)
const SNOWMAN_COORDS := Vector2i(5, 7)
const PLATFORM_COORDS := Vector2i(7, 2)

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

func _ready() -> void:
	MusicManager.play_level()
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 7 — Function")
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Konsep terakhir yang kita akan pelajari adalah: [b]function[/b].",
		"Function adalah [b]sekumpulan perintah[/b] yang diberi satu nama. Daripada menulis perintah berulang, kamu cukup memanggil namanya.",
		"Cara membuatnya pakai kata [code]def[/code]. Lihat kodenya: [code]def secure():[/code] — ini membuat function bernama [b]secure[/b].",
		"Perintah di dalam function ditulis sedikit ke kanan atau yang dikatakan sebagai indent. Bagian ini merupakan isi function, yaitu perintah yang akan dijalankan saat function dipanggil.",
		"Untuk menjalankannya, kamu [b]memanggil[/b] namanya: [code]secure()[/code]. Lihat baris paling bawah.",
		"Di level ini, function [code]secure[/code] akan mengubah lingkungan. [code]danger[/code] menentukan apakah area berbahaya, dan [code]spike.tile()[/code] mengubah jenis tile.",
		"Susun isi function agar area menjadi aman dan bisa dilewati. Perhatikan: mengubah tampilan saja belum tentu menghilangkan bahaya.",
		"Isi kedua bagian kosong dengan benar. Good luck!",
	]
	sensen.start_briefing(dialogue)

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["danger = False", "danger = True", "danger = 100"],
		["spike.tile(\"snowman\")", "spike.tile(\"platform \")", "remove_tiles()"],
	]
	logic_panel.setup(
		"# def membuat function bernama secure.\n# Isi function menentukan apa yang terjadi saat dipanggil.\ndef secure():\n    {BLANK_0}\n    {BLANK_1}\n\nsecure()",
		opts,
		"level_7_function.py",
		"Susun isi function secure():"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	# evaluator translates each choice into an action code; the world shows right/wrong
	var actions := RuleEvaluator.evaluate_level7(choices)
	_run_danger_action(actions[0])
	_run_tile_action(actions[1])
	print("[Level7] actions: ", actions)

# BLANK 0: danger (SpikeZone) action
func _run_danger_action(action: String) -> void:
	match action:
		"disable_danger":
			spike_zone.monitoring = false
		"enable_danger":
			spike_zone.monitoring = true
		"invalid":
			pass   # danger stays on

# BLANK 1: tile action
func _run_tile_action(action: String) -> void:
	match action:
		"tile_snowman":
			# turn spike tiles into snowman (visually safe)
			for cell in spike_layer.get_used_cells():
				if spike_layer.get_cell_atlas_coords(cell) == SPIKE_COORDS:
					spike_layer.set_cell(cell, SOURCE_ID, SNOWMAN_COORDS)
				if spike_layer.get_cell_atlas_coords(cell) == PLATFORM_COORDS:
					spike_layer.set_cell(cell, SOURCE_ID, SNOWMAN_COORDS)
		"tile_platform":
			# turn snowman back into spike new hazard on safe ground
			for cell in spike_layer.get_used_cells():
				if spike_layer.get_cell_atlas_coords(cell) == SPIKE_COORDS:
					spike_layer.set_cell(cell, SOURCE_ID, PLATFORM_COORDS)
				if spike_layer.get_cell_atlas_coords(cell) == SNOWMAN_COORDS:
					spike_layer.set_cell(cell, SOURCE_ID, PLATFORM_COORDS)
		"remove_platform":
			# erase all platform tiles footing vanishes, player falls
			for cell in platform_layer.get_used_cells():
				platform_layer.erase_cell(cell)
		"invalid":
			pass

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		_show_victory()
		UserConfig.mark_cleared(7)
		print("[Level7] WIN")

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
	SceneTransition.change_scene("res://scenes/levels/level_8.tscn")
	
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
