extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform_kiri: AnimatableBody2D = $LeftPlatform
@onready var platform_kanan: AnimatableBody2D = $RightPlatform
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var lever: Area2D = $LeverController
@onready var sensen: Control = $SensenGuide


var world_state: bool = true

const LEFT_DIAM := -90.0     
const LEFT_AKTIF := -180.0  
const RIGHT_DIAM := -90.0 
const RIGHT_AKTIF := 0.0    


var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

func _ready() -> void:
	MusicManager.play_level()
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
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Selamat datang kembali! Di level ini ada mekanik baru: ladder dan juga lever",
		"Karakter kamu bisa naik ladder dengan hold space button ketika kamu berada di area ladder.",
		"Lever punya dua posisi — kiri atau kanan. [code]lever.is_right[/code] bernilai [b]True[/b] jika lever ke kanan, [b]False[/b] jika ke kiri.",
		"Dekati lever dan tekan [b]F[/b] untuk menggerakkannya.",
		"Kali ini ada dua platform. Kondisi yang kamu pilih menentukan platform mana yang menjadi jembatan — tapi hanya satu yang benar.",
		"Baca posisi lever, lalu pilih kondisi yang cocok. Good luck!",
	]
	sensen.start_briefing(dialogue)
	
func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["lever.is_active", "lever.is_off", "lever.is_right == None"],
	]
	logic_panel.setup(
		"# lever bernilai aktif ketika berada di posisi kanan, bernilai off jika ke kiri.\n# rotate() memutar platform. Hanya satu platform yang jadi jembatan benar.\nif {BLANK_0}:\n    left_platform.rotate(-180)   \nelse:\n    right_platform.rotate(0)    ",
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
		_show_victory()
		UserConfig.mark_cleared(2)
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
	SceneTransition.change_scene("res://scenes/levels/level_3.tscn")
	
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
	
func _on_lever_changed(is_right: bool) -> void:
	world_state = is_right
	print("[Level2] lever -> world_state: ", world_state)
