extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

@onready var terminal_a: Area2D = $PlatformA/TerminalA
@onready var terminal_b: Area2D = $PlatformB/TerminalB
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform_a: AnimatableBody2D = $PlatformA
@onready var platform_b: AnimatableBody2D = $PlatformB
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var sensen: Control = $SensenGuide
@onready var coords_label: Label = $UILayer/CoordsLabel   # bottom-right position display
@export var move_time: float = 1.2
@export var FIXED_VERTICAL := 80 # only for platform B

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer =  null

var active_platform: String = ""    # "A" or "B" — which platform is being configured
var terminal_a_used: bool = false   # one-time use
var terminal_b_used: bool = false

func _ready() -> void:
	MusicManager.play_level()
	terminal_a.terminal_activated.connect(_on_terminal_a)
	terminal_b.terminal_activated.connect(_on_terminal_b)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_spike)
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 9 — Function")
	_start_sensen_briefing()

# show both platforms' positions (helps player compute distance)
func _process(_delta: float) -> void:
	coords_label.text = "Platform A: (%d, %d)\nPlatform B: (%d, %d)" % [
		int(platform_a.position.x), int(platform_a.position.y),
		int(platform_b.position.x), int(platform_b.position.y)
	]

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Konsep function terakhir yang akan aku ajarkan adalah: [b]parameter[/b].",
		"Sampai sekarang function kita selalu melakukan hal yang sama. Dengan parameter, satu function bisa memberi [b]hasil berbeda[/b] tergantung nilai yang kamu beri.",
		"Lihat kodenya: [code]def move_horizontal(distance):[/code] — kata [b]distance[/b] di dalam kurung adalah parameter.",
		"Saat kamu memanggil [code]move_horizontal(125)[/code], angka 125 masuk sebagai [code]distance[/code], dan platform bergerak sejauh itu.",
		"Angka [b]positif[/b] menggerakkan ke kanan atau bawah, angka [b]negatif[/b] ke kiri atau atas.",
		"Lihat posisi [b]Platform A[/b] dan [b]Platform B[/b] di pojok kanan bawah untuk membantu memperkirakan nilai yang kamu butuhkan.",
		"Ada dua platform, masing-masing dengan terminalnya sendiri. Isi nilai yang tepat agar platform membentuk jalan.",
		"[b]Perhatikan[/b]: tiap terminal hanya bisa dipakai [b]sekali[/b]. Pikirkan baik-baik sebelum menjalankan. Good luck!",
	]
	sensen._start_briefing(dialogue)

func _on_terminal_a(_terminal: Node) -> void:
	if terminal_a_used:
		return
	active_platform = "A"
	# platform A: horizontal first, then vertical
	var opts: Array = [
		["125", "-230", "-455"],   # BLANK_0: horizontal value
		["215", "-355", "-390"],    # BLANK_1: vertical value
	]
	logic_panel.setup(
		"# Function menerima nilai (parameter) untuk menggerakkan platform.\ndef move_horizontal(distance):\n    platform.x = platform.x + distance\n\ndef move_vertical(distance):\n    platform.y = platform.y + distance\n\nmove_horizontal({BLANK_0})\nmove_vertical({BLANK_1})",
		opts,
		"level_9_platform_A.py",
		"Isi nilai untuk menggerakkan Platform A:"
	)
	logic_panel.open()

func _on_terminal_b(_terminal: Node) -> void:
	if terminal_b_used:
		return
	active_platform = "B"
	# platform B: vertical first, then horizontal, then vertical (fixed)
	var opts: Array = [
		["70", "175", "365"],    # BLANK_0: first vertical
		["120", "-270", "-540"],   # BLANK_1: horizontal
	]
	logic_panel.setup(
		"# Function menerima nilai (parameter) untuk menggerakkan platform.\ndef move_horizontal(distance):\n    platform.x = platform.x + distance\n\ndef move_vertical(distance):\n    platform.y = platform.y + distance\n\nmove_vertical({BLANK_0})\nmove_horizontal({BLANK_1})\nmove_vertical(%d)" % FIXED_VERTICAL,
		opts,
		"level_9_platform_B.py",
		"Isi nilai untuk menggerakkan Platform B:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	if active_platform == "A":
		terminal_a_used = true   # avoid player to access terminal whilst the platform is moving
		var dx := int(choices[0])
		var dy := int(choices[1])
		await _move_platform_a(platform_a, dx, dy)
	elif active_platform == "B":
		terminal_b_used = true   # avoid player to access terminal whilst the platform is moving
		var dy1 := int(choices[0])
		var dx := int(choices[1])
		await _move_platform_b(platform_b, dy1, dx, FIXED_VERTICAL)

# platform A: move horizontal, then vertical
func _move_platform_a(platform: AnimatableBody2D, dx: int, dy: int) -> void:
	var t1 := create_tween()
	t1.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t1.tween_property(platform, "position:x", platform.position.x + dx, move_time)
	await t1.finished
	var t2 := create_tween()
	t2.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t2.tween_property(platform, "position:y", platform.position.y + dy, move_time)
	await t2.finished

# platform B: vertical → horizontal → vertical (last is fixed)
func _move_platform_b(platform: AnimatableBody2D, dy1: int, dx: int, dy2: int) -> void:
	var t1 := create_tween()
	t1.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t1.tween_property(platform, "position:y", platform.position.y + dy1, move_time)
	await t1.finished
	var t2 := create_tween()
	t2.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t2.tween_property(platform, "position:x", platform.position.x + dx, move_time)
	await t2.finished
	var t3 := create_tween()
	t3.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t3.tween_property(platform, "position:y", platform.position.y + dy2, move_time)
	await t3.finished

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		_show_victory()
		UserConfig.mark_cleared(9)
		print("[Level9] WIN")

func _on_fall(body: Node) -> void:
	if body.is_in_group("player") and defeat_screen == null:
		_show_defeat()

func _on_spike(body: Node) -> void:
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
	SceneTransition.change_scene("res://scenes/levels/level_10.tscn")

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
