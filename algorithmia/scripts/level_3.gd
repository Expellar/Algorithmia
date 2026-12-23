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
@onready var spike_zone: Area2D = $SpikeZone
@onready var lever_a: Area2D = $LeverA
@onready var lever_b: Area2D = $LeverB
@onready var sensen: Control = $SensenGuide
@onready var coords_label: Label = $UILayer/CoordsLabel   

var state_a: bool = false
var state_b: bool = false

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

func _ready() -> void:
	MusicManager.play_level()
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
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Di level ini kamu butuh mengatur [b]dua lever[/b]. Perhatikan kata [code]and[/code] pada kodenya.",
		"[code]and[/code] berarti [b]KEDUA[/b] kondisi harus terpenuhi bersamaan. Kalau salah satu lever salah, kode tidak akan berjalan.",
		"Selain bergerak, platform sekarang bisa diputar memakai [code]platform.rotate()[/code] dengan memasukkan besar derajatnya.",
		"[code]move_to()[/code] memindahkan platform ke posisi [b]y[/b] tertentu. Lihat [b]Platform Pos y[/b] di pojok kanan bawah untuk tahu posisi platform sekarang.",
		"Nilai y yang [b]lebih kecil[/b] memindahkan platform ke atas, yang [b]lebih besar[/b] ke bawah.",
		"Atur lever A dan lever B agar sesuai kondisi yang ditampilkan.",
		"Lalu lengkapi kodenya agar platform [b]berputar[/b] dan [b]bergerak[/b] membentuk jembatan.",
		"Good luck!",
	]
	sensen._start_briefing(dialogue)
	
func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["platform.rotate(-90)", "platform.move_to(-500)", "platform.stay()"],
		["platform.rotate(90)", "platform.move_to(500)", "platform.stay()"],
	]
	logic_panel.setup(
		"# Atur kedua lever agar kondisi terpenuhi,\n# lalu lengkapi aksi untuk membuka jembatan.\nif lever_A.is_active and lever_B.is_off:\n    {BLANK_0}\n    {BLANK_1}",
		opts,
		"level_3_ifelse.py",
		"Cocokkan lever dan lengkapi aksi:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	print("[Level3] choices: ", choices)
	var condition_met := state_a and not state_b
	print("[Level3] condition_met: ", condition_met, " state_a: ", state_a, " state_b: ", state_b)
	if condition_met:
		await _run_action(choices[0])
		await _run_action(choices[1])
		print("[Level3] actions done")
	else:
		print("[Level3] condition NOT met")

func _run_action(action: String) -> void:
	match action:
		"platform.rotate(-90)":
			await _rotate_platform(-90)
		"platform.rotate(90)":
			await _rotate_platform(90)
		"platform.move_to(-500)":
			await _move_platform(-500)
		"platform.move_to(500)":
			await _move_platform(500)
		"platform.stay()":
			pass   # do nothing

func _rotate_platform(degrees: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(platform, "rotation_degrees", platform.rotation_degrees + degrees, 0.5)
	await tween.finished

func _move_platform(target_y: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(platform, "position:y", target_y, 0.5)
	await tween.finished

func _process(_delta: float) -> void:
	# show platform position
	coords_label.text = "Platform y: %d" % int(platform.position.y)
	
func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		_show_victory()
		UserConfig.mark_cleared(3)
		print("[Level3] WIN")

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
	SceneTransition.change_scene("res://scenes/levels/level_4.tscn")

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
