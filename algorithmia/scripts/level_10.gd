extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var top_platform: AnimatableBody2D = $TopPlatform
@onready var bottom_platform: AnimatableBody2D = $BottomPlatform
@onready var lever_a: Area2D = $LeverController
@onready var lever_b: Area2D = $LeverController2
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $FinishLine/TargetZone
@onready var checkpoint_zone: Area2D = $CheckpointZone
@onready var win_announcement: Label = $FinishLine/TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var spike_topplatform: Area2D = $TopPlatform/Spike
@onready var spike_botplatform: Area2D = $BottomPlatform/Spike
@onready var camera: Camera2D = $Camera2D
@onready var world_blocker_stage1: StaticBody2D = $WorldBlocker
@onready var world_blocker_stage2: CollisionShape2D = $WorldBlocker2/CollisionShape2D
@onready var checkpoint_zone2: Area2D = $CheckpointZone2
@onready var sensen: Control = $Camera2D/SensenGuide

# STAGE 2 nodes
@onready var terminal2: Area2D = $Terminal2
@onready var gear: Node2D = $GearIndicator
@onready var lever_d: Area2D = $LeverController3   # stops the gear
@onready var lever_c: Area2D = $LeverController4   # raises the block
@onready var block: AnimatableBody2D = $Block

# STAGE 3 nodes
@onready var terminal3: Area2D = $Terminal3
@onready var moving_platform: AnimatableBody2D = $MovingPlatform
@onready var moving_platform2: AnimatableBody2D = $MovingPlatform2
@onready var lever_1: Area2D = $LeverController5
@onready var lever_2: Area2D = $LeverController6
@onready var lever_3: Area2D = $LeverController7
@onready var flag_platform: AnimatableBody2D = $FinishLine
@onready var world_blocker_stage3: StaticBody2D = $WorldBlocker3
@onready var top_platform_spikes: Area2D = $MovingPlatform/Area2D
@onready var bot_platform_spikes: Area2D = $MovingPlatform2/Area2D
@onready var flag_platform_spikes: Area2D = $FinishLine/Area2D

@export var stage2_camera_pos: Vector2
@export var pan_duration: float = 2.0
@export var move_distance: float = 200.0
@export var move_speed: float = 2.0

# STAGE 2 exports
@export var gear_step_angle: float = 90.0
@export var gear_step_time: float = 0.5
@export var block_move_distance: float = 100.0
@export var step_wait_time: float = 3.0

# STAGE 3 exports
@export var stage3_camera_pos: Vector2 = Vector2(2881, -324)
@export var spike_left_bound: float = 2340.0
@export var spike_right_bound: float = 3313.0
@export var spike_move_time: float = 5.0
@export var flag_move_distance: float = 150.0

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer = null

var top_start_y: float
var bottom_start_y: float
var lever_active: bool = false
var platforms_running: bool = false
var active_tween: Tween = null
var code_correct: bool = false

var checkpoint_position: Vector2
var checkpoint_reached: bool = false

# STAGE 2 state
var gear_running: bool = false
var block_raised: bool = false
var block_start_y: float
var stage2_while_condition: String = ""

# STAGE 3 state
var stage3_running: bool = false
var stage3_op_0: String = ""
var stage3_op_1: String = ""
var flag_platform_start_x: float
var flag_moved: bool = false

func _ready() -> void:
	MusicManager.play_level()
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	checkpoint_zone.body_entered.connect(_on_checkpoint_reached)
	checkpoint_zone2.body_entered.connect(_on_checkpoint2_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_spike)
	spike_topplatform.body_entered.connect(_on_spike)
	spike_botplatform.body_entered.connect(_on_spike)
	top_platform_spikes.body_entered.connect(_on_spike)
	bot_platform_spikes.body_entered.connect(_on_spike)
	flag_platform_spikes.body_entered.connect(_on_spike)
	lever_a.lever_changed.connect(_on_lever_changed)
	lever_b.lever_changed.connect(_on_lever_changed)
	target_zone.body_entered.connect(_on_target_reached)
	terminal2.terminal_activated.connect(_on_terminal2_activated)
	lever_d.lever_changed.connect(_on_lever_d_changed)
	lever_c.lever_changed.connect(_on_lever_c_changed)
	terminal3.terminal_activated.connect(_on_terminal3_activated)
	top_start_y = top_platform.position.y
	bottom_start_y = bottom_platform.position.y
	block_start_y = block.position.y
	flag_platform_start_x = flag_platform.position.x
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 10 — Combined")

	if UserConfig.temp_checkpoint_active:
		# respawn from checkpoint
		await get_tree().process_frame
		var player := get_tree().get_first_node_in_group("player")
		if player:
			player.global_position = UserConfig.temp_checkpoint
		checkpoint_reached = true
		if UserConfig.temp_checkpoint_stage == 3:
			camera.global_position = stage2_camera_pos
			for child in world_blocker_stage1.get_children():
				if child is CollisionShape2D:
					child.set_deferred("disabled", true)
			world_blocker_stage2.set_deferred("disabled", true)
			pan_to_stage3()   # auto-walk + dialog stage 3
		else:
			camera.global_position = stage2_camera_pos
			for child in world_blocker_stage1.get_children():
				if child is CollisionShape2D:
					child.set_deferred("disabled", true)
			pan_to_stage2()   # auto-walk + dialog stage 2
	else:
		# fresh start — dialog stage 1
		_sensen_stage1()

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["lever_A.is_active", "lever_A.is_off", "top.at_limit"],
		["lever_B.is_active", "lever_B.is_off", "top.at_limit"],
	]
	logic_panel.setup(
		"# Function membungkus gerakan platform.\n#lever_right = aktif, lever_kiri = off \ndef move_platforms():\n    top_platform.move_down()\n    bottom_platform.move_up()\n\nwhile {BLANK_0} and {BLANK_1}:\n    if top_platform.at_limit:\n        top_platform.reverse()\n        bottom_platform.reverse()\n    else:\n        move_platforms()",
		opts,
		"level_10_combined.py",
		"Lengkapi kondisi agar platform bergerak:"
	)
	logic_panel.open()

# SENSEN DIALOGS
func _sensen_stage1() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Wah, akhirnya kita sampai di level puncak! Semua ilmu yang sudah kamu kumpulkan bakal diuji di sini.",
		"Di stage pertama ini, ada dua platform dan dua lever. Ingat konsep [code]and[/code]—kedua syaratnya harus benar, ya!",
		"Nyalakan platformnya, lalu matikan kedua lever di waktu yang pas. Good luck!",
	]
	sensen.start_briefing(dialogue)

func _sensen_stage2() -> void:
	var dialogue: Array[String] = [
		"Masuk ke stage dua! Gear ini bakal terus berputar selama lever-nya aktif. Cari celah buat menghentikannya di posisi yang tepat.",
		"Manfaatkan trampolin di sekitar buat melompat ke arah bendera. Kamu pasti bisa!",
	]
	sensen.start_briefing(dialogue)

func _sensen_stage3() -> void:
	var dialogue: Array[String] = [
		"Stage terakhir! Ada tiga lever, tapi masing-masing punya timer. Kamu harus gerak cepat!",
		"Pilih operator logika yang paling pas, lalu aktifkan ketiganya secara bersamaan. Tunjukkan kehebatanmu, programmer!",
	]
	sensen.start_briefing(dialogue)

func _sensen_finish() -> void:
	var dialogue: Array[String] = [
		"Luar biasa! Kamu berhasil menaklukkan semuanya! Siapa bilang pemula tidak bisa? Kamu buktinya.",
		"Sekarang kamu sudah paham konsep [b]if-else[/b], [b]loop[/b], sampai [b]function[/b] dengan sangat baik.",
		"Bekal ini sudah lebih dari cukup untuk mulai belajar pemrograman yang lebih dalam. Aku bangga banget sama progress-mu!",
		"Terima kasih sudah belajar bareng Sensen sejauh ini. Sampai jumpa di petualangan coding berikutnya, programmer!",
	]
	sensen.start_briefing(dialogue)
	
# STAGE 2 TERMINAL
func _on_terminal2_activated(_terminal: Node) -> void:
	var opts: Array = [
		["lever_D.is_active", "lever_D.is_off", "True"],
	]
	logic_panel.setup(
		"# rotate memutar gear sesuai sudut yang diberikan.\n#lever_right = aktif, lever_kiri = off \ndef rotate(angle):\n    gear.angle = gear.angle + angle\n\n# move_up menaikkan block sejauh jarak yang diberikan.\ndef move_up(distance):\n    block.y = block.y - distance\n\n# while mengulang selama kondisi benar.\nwhile {BLANK_0}:\n    rotate(90)\n    if lever_C.is_active:\n        move_up(100)",
		opts,
		"level_10_stage2.py",
		"Pilih kondisi agar gear bisa dihentikan:"
	)
	logic_panel.open()

# STAGE 3 TERMINAL
func _on_terminal3_activated(_terminal: Node) -> void:
	var opts: Array = [
		["or", "and", "not"],
		["or", "and", "not"],
	]
	logic_panel.setup(
		"# or  = benar jika SALAH SATU kondisi benar.\n# and = benar jika SEMUA kondisi benar.\n#lever_right = aktif, lever_kiri = off \n\n# move_platforms menggerakkan dua platform; jika di batas, berbalik arah.\ndef move_platforms():\n    if spike_top.at_edge:\n        spike_top.reverse()\n    else:\n        spike_top.move()\n    if spike_bottom.at_edge:\n        spike_bottom.reverse()\n    else:\n        spike_bottom.move()\n\n# Loop berjalan selama masih ada lever yang belum aktif.\n# Pilih operator agar loop berhenti saat SEMUA lever aktif.\nwhile lever_1.is_off {BLANK_0} lever_2.is_off {BLANK_1} lever_3.is_off:\n    move_platforms()\n\n# Saat loop selesai (semua lever aktif), jalan ke flag terbuka.\nflag_platform.move_right()",
		opts,
		"level_10_stage3.py",
		"Pilih operator logika yang tepat:"
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	# stage 3: two operator blanks (or/and/not)
	if choices.size() == 2 and choices[0] in ["or", "and", "not"]:
		_run_stage3(choices)
		return

	# stage 1: two blanks about lever_A/B
	if choices.size() >= 2:
		code_correct = (choices[0] == "lever_A.is_active" and choices[1] == "lever_B.is_active")
		if code_correct:
			lever_active = true
			_start_platforms()
			print("[Level10] stage 1 correct — platforms moving.")
		else:
			print("[Level10] stage 1 wrong code")
		return

	# stage 2: one blank (while condition) — run literally
	stage2_while_condition = choices[0]
	gear_running = false
	await get_tree().process_frame
	if _while_condition_true():
		_run_gear_loop()
	print("[Level10] stage 2 — condition: ", stage2_while_condition)

func _while_condition_true() -> bool:
	match stage2_while_condition:
		"lever_D.is_active": return lever_d.is_right
		"lever_D.is_off": return not lever_d.is_right
		"True": return true
		_: return false

# STAGE 1 PLATFORMS
func _start_platforms() -> void:
	if platforms_running:
		return
	platforms_running = true
	_move_cycle(true)

func _move_cycle(going_down: bool) -> void:
	if not lever_active:
		platforms_running = false
		return
	var top_target: float
	var bottom_target: float
	if going_down:
		top_target = top_start_y + move_distance
		bottom_target = bottom_start_y - move_distance
	else:
		top_target = top_start_y
		bottom_target = bottom_start_y
	active_tween = create_tween()
	active_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	active_tween.tween_property(top_platform, "position:y", top_target, move_speed)
	active_tween.parallel().tween_property(bottom_platform, "position:y", bottom_target, move_speed)
	await active_tween.finished
	if lever_active:
		_move_cycle(not going_down)
	else:
		platforms_running = false

func _on_lever_changed(_is_right: bool) -> void:
	if not code_correct:
		return
	if not lever_a.is_right and not lever_b.is_right:
		lever_active = false
		if active_tween != null and active_tween.is_valid():
			active_tween.kill()
		platforms_running = false
		print("[Level10] both levers off — platforms stop")
	else:
		if not lever_active:
			lever_active = true
			_start_platforms()

# STAGE 2 GEAR + BLOCK
func _run_gear_loop() -> void:
	if gear_running:
		return
	gear_running = true
	while _while_condition_true():
		await gear.rotate_one_step()
		if lever_c.is_right and not block_raised:
			_raise_block()
		await get_tree().create_timer(step_wait_time).timeout
	gear_running = false

func _raise_block() -> void:
	block_raised = true
	var tween := create_tween()
	tween.tween_property(block, "position:y", block_start_y - block_move_distance, 0.5)

func _on_lever_d_changed(_is_right: bool) -> void:
	if _while_condition_true() and not gear_running:
		_run_gear_loop()

func _on_lever_c_changed(_is_right: bool) -> void:
	pass

# STAGE 3 SYSTEM
func _run_stage3(choices: Array[String]) -> void:
	stage3_op_0 = choices[0]
	stage3_op_1 = choices[1]
	_start_stage3_system()
	print("[Stage3] system running, operators: ", stage3_op_0, " ", stage3_op_1)

func _start_stage3_system() -> void:
	if stage3_running:
		return
	stage3_running = true
	_move_spike_loop(moving_platform, true)
	_move_spike_loop(moving_platform2, false)
	_check_levers_loop()

func _move_spike_loop(platform: AnimatableBody2D, go_right_first: bool) -> void:
	var going_right := go_right_first
	while stage3_running:
		if not is_inside_tree():
			return
		var target_x := spike_right_bound if going_right else spike_left_bound
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(platform, "position:x", target_x, spike_move_time)
		await tween.finished
		going_right = not going_right

# the while loop: runs while the lever condition is true (based on chosen operators)
func _check_levers_loop() -> void:
	while stage3_running and _stage3_condition_true():
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if not flag_moved and _all_levers_active():
		stage3_running = false
		# lock all levers on (stop their timers)
		if lever_1.has_method("lock_on"): lever_1.lock_on()
		if lever_2.has_method("lock_on"): lever_2.lock_on()
		if lever_3.has_method("lock_on"): lever_3.lock_on()
		_move_flag_platform()

# evaluate "lever_1.is_off OP lever_2.is_off OP lever_3.is_off" with chosen operators
func _stage3_condition_true() -> bool:
	var off_1: bool = not lever_1.is_right
	var off_2: bool = not lever_2.is_right
	var off_3: bool = not lever_3.is_right

	var first: bool
	match stage3_op_0:
		"or": first = off_1 or off_2
		"and": first = off_1 and off_2
		"not": first = off_1
		_: first = false

	match stage3_op_1:
		"or": return first or off_3
		"and": return first and off_3
		"not": return first
		_: return false

func _all_levers_active() -> bool:
	return lever_1.is_right and lever_2.is_right and lever_3.is_right

func _move_flag_platform() -> void:
	flag_moved = true
	var tween := create_tween()
	tween.tween_property(flag_platform, "position:x", flag_platform_start_x + flag_move_distance, 0.8)

# CHECKPOINTS
func _on_checkpoint_reached(body: Node) -> void:
	if body.is_in_group("player") and not checkpoint_reached:
		checkpoint_reached = true
		checkpoint_position = body.global_position
		UserConfig.temp_checkpoint = body.global_position
		UserConfig.temp_checkpoint_active = true
		UserConfig.temp_checkpoint_stage = 2
		pan_to_stage2()

func _on_checkpoint2_reached(body: Node) -> void:
	if body.is_in_group("player"):
		checkpoint_reached = true
		checkpoint_position = body.global_position
		UserConfig.temp_checkpoint = body.global_position
		UserConfig.temp_checkpoint_active = true
		UserConfig.temp_checkpoint_stage = 3
		pan_to_stage3()

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		stage3_running = false
		UserConfig.temp_checkpoint_active = false
		_sensen_finish()
		await sensen.briefing_finished
		UserConfig.mark_cleared(10)
		_show_victory()
		print("[Level10] WIN")

# DEFEAT / VICTORY
func _on_fall(body: Node) -> void:
	if body.is_in_group("player") and defeat_screen == null:
		_show_defeat()

func _on_spike(body: Node) -> void:
	if body.is_in_group("player") and defeat_screen == null:
		_show_defeat()

func _show_defeat() -> void:
	stage3_running = false
	get_tree().paused = true
	hud.visible = false
	defeat_screen = DEFEAT_SCENE.instantiate()
	defeat_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(defeat_screen)
	defeat_screen.retry_pressed.connect(_on_retry)
	defeat_screen.checkpoint_retry_pressed.connect(_on_checkpoint_retry)
	defeat_screen.menu_pressed.connect(_on_menu)
	if defeat_screen.has_method("show_checkpoint_option"):
		defeat_screen.show_checkpoint_option(checkpoint_reached)

func _show_victory() -> void:
	get_tree().paused = true
	hud.visible = false
	victory_screen = VICTORY_SCENE.instantiate()
	victory_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(victory_screen)
	victory_screen.next_level_pressed.connect(_on_next_level)
	victory_screen.level_selection_pressed.connect(_on_back_to_title)   # ← to title
	if victory_screen.has_method("set_game_complete"):
		victory_screen.set_game_complete()

func _on_next_level() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	SceneTransition.change_scene("res://scenes/levels.tscn")

func _on_level_selection() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	SceneTransition.change_scene("res://scenes/levels.tscn")

func _on_retry() -> void:
	UserConfig.temp_checkpoint_active = false
	SfxManager.play("button_clicked")
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_checkpoint_retry() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu() -> void:
	UserConfig.temp_checkpoint_active = false
	SfxManager.play("button_clicked")
	get_tree().paused = false
	SceneTransition.change_scene("res://scenes/levels.tscn")

func _on_back_to_title() -> void:
	SfxManager.play("button_clicked")
	get_tree().paused = false
	SceneTransition.change_scene("res://scenes/title_screen.tscn")

# CAMERA PANS
func pan_to_stage2() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("set_auto_walk"):
		player.set_auto_walk(true)
	for child in world_blocker_stage1.get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "global_position", stage2_camera_pos, pan_duration)
	await tween.finished
	if player and player.has_method("set_auto_walk"):
		player.set_auto_walk(false)
		world_blocker_stage2.set_deferred("disabled", false)
	print("[Level10] at stage 2")
	_sensen_stage2()

func pan_to_stage3() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("set_auto_walk"):
		player.set_auto_walk(true)
	# disable blocker stage 2 (to be able to go to stage 3)
	for child in $WorldBlocker2.get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "global_position", stage3_camera_pos, pan_duration)
	await tween.finished
	if player and player.has_method("set_auto_walk"):
		player.set_auto_walk(false)
		# enable blocker stage 3 (block path back to stage 2)
		for child in world_blocker_stage3.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", false)
	print("[Level10] at stage 3")
	_sensen_stage3()

# RESPAWN
func _respawn_at_checkpoint() -> void:
	if defeat_screen != null:
		defeat_screen.queue_free()
		defeat_screen = null
	hud.visible = true
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = checkpoint_position
		player.velocity = Vector2.ZERO
	camera.global_position = stage2_camera_pos
	_reset_stage2()

func _reset_stage2() -> void:
	gear_running = false
	block_raised = false
	block.position.y = block_start_y
