extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform: AnimatableBody2D = $LogicPlatform
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var sensen: Control = $SensenGuide

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null
var world_state: bool = true

func _ready() -> void:
	MusicManager.play_level()
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 1 — If-Else")
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Halo! Aku Sensen, aku akan menjadi guide kamu dalam pembelajaran logika pemrograman.",
		"Sebelum itu ini adalah cara menggerakan karakter kamu, cara bergerak: tekan [b]A[/b] untuk kiri, [b]D[/b] untuk kanan, dan [b]Spasi[/b] untuk melompat.",
		"Di depan kamu ada sebuah [b]terminal[/b] yang bentuknya seperti tombol. Dekati, lalu tekan [b]F[/b] untuk membukanya.",
		"Di dalam terminal ada kode. Tugasmu adalah mengisi bagian kosong agar kode berjalan benar, dan kamu dapat ke posisi flag untuk lanjut ke next level",
		"Platform mewakili platform yang bisa digerakkan. platform.move_to() memindahkannya.",
		"Di level ini kamu belajar [b]if-else[/b]: jika (if) kondisi benar, akan melakukan satu hal, jika tidak (else), melakukan hal lain.",
		"Pilih kondisi yang benar agar platform turun menjadi jembatan. Lalu seberangi menuju flag. Good luck!",
	]
	sensen._start_briefing(dialogue)

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["1 + 1 == 2", "1 + 1 == 3", "10 > 50"],
	]
	logic_panel.setup(
		"# move_to() menggerakkan platform ke posisi tertentu.\n# target_y kecil = naik, target_y besar = turun.\ndef update_platform(lever, platform):\n	if {BLANK_0}:\n		platform.move_to(target_y=200)	\n	else:\n		platform.move_to(target_y=54)",
		opts,
		"level_1_ifelse.py",
		"Pilih kondisi yang benar:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	# evaluate the chosen condition
	var condition_result := _eval_condition(choices[0])
	if condition_result:
		_move_platform(200)   # if condition: platform goes down 
		print("if branch platform down (y=200)") # debug
	else:
		_move_platform(54)    # else condition: platform goes up
		print("else branch platform up (y=54)") # debug

# move the platform
func _move_platform(target_y: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(platform, "position:y", target_y, 0.5)

# evaluate the chosen condition to true/false
func _eval_condition(cond: String) -> bool:
	match cond:
		"1 + 1 == 2": return true    # correct condition
		"1 + 1 == 3": return false   # false
		"10 > 50": return false      # false (10 is not > 50)
		_: return false

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		_show_victory()
		UserConfig.mark_cleared(1)
		print("[Level1] WIN")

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
	SceneTransition.change_scene("res://scenes/levels/level_2.tscn")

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
