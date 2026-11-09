extends Node2D
const DEFEAT_SCENE := preload("res://scenes/defeat_screen.tscn")
const VICTORY_SCENE := preload("res://scenes/victory_screen.tscn")

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var gate: AnimatableBody2D = $Gate
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel
@onready var fall_zone: Area2D = $FallZone
@onready var spike_zone: Area2D = $SpikeZone
@onready var spike_zone_start: Node2D = $"SpikeZone(startingpoint)"
@onready var spike_zone_swapped: Node2D = $"SpikeZone(swapped)"
@onready var spike_layer: TileMapLayer = $SpikeLayer
@onready var sensen: Control = $SensenGuide

const SOURCE_ID := 0
const SPIKE_COORDS := Vector2i(8, 3)
const SNOWMAN_COORDS := Vector2i(5, 7)
const PLATFORM_COORDS := Vector2i(7, 2)

var defeat_screen: CanvasLayer = null
var victory_screen: CanvasLayer =  null
var using_swapped: bool = false   # false = start active, true = swapped active

func _ready() -> void:
	MusicManager.play_level()
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	target_zone.body_entered.connect(_on_target_reached)
	fall_zone.body_entered.connect(_on_fall)
	spike_zone.body_entered.connect(_on_spike)
	spike_zone_start.body_entered.connect(_on_spike)
	spike_zone_swapped.body_entered.connect(_on_spike)
	spike_zone_start.monitoring = true
	spike_zone_swapped.monitoring = false
	win_announcement.visible = false
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 8 — Function")
	_start_sensen_briefing()

func _start_sensen_briefing() -> void:
	await get_tree().process_frame
	var dialogue: Array[String] = [
		"Kamu sudah belajar cara membuat dan memanggil function. Sekarang, kita naik satu tingkat!",
		"Ternyata, sebuah function juga bisa memanggil function lain. Lihat [code]activate[/code] — function ini bisa menjalankan [code]change_tile[/code], [code]raise_gate[/code], dan [code]lock[/code].",
		"Tapi hati-hati! [b]Urutan[/b] pemanggilan sangat penting. Gerbang harus [b]naik dulu[/b], baru [b]dikunci[/b]. Kalau dikunci dulu, gerbang tidak akan bisa naik.",
		"Lengkapi [code]change_tile[/code], lalu atur urutan function di [code]activate[/code] agar semuanya berjalan dengan benar.",
		"Petunjuk kecil: [code]snowman.tile = \"spike\"[/code] sudah ada di dalam [code]change_tile[/code]. Sekarang, coba cari tahu apa yang perlu kamu lakukan. Good Luck!",
	]
	sensen.start_briefing(dialogue)

func _connect_spike_zones(container: Node2D) -> void:
	for child in container.get_children():
		if child is Area2D:
			child.body_entered.connect(_on_spike)

func _set_zone_active(container: Node2D, active: bool) -> void:
	for child in container.get_children():
		if child is Area2D:
			child.set_deferred("monitoring", active)

func _on_terminal_activated(_terminal: Node) -> void:
	var opts: Array = [
		["spike.tile = \"snowman\"", "spike.tile = \"platform\""],    # BLANK_0
		["raise_gate()", "lock()", "change_tile()"],                  # BLANK_1
		["raise_gate()", "lock()", "change_tile()"],                  # BLANK_2
		["raise_gate()", "lock()", "change_tile()"],                  # BLANK_3
	]
	logic_panel.setup(
		"# Function bisa memanggil function lain.\n
		# Lengkapi isi change_tile, lalu susun urutan pemanggilan.\n\n
		def change_tile():\n
		    {BLANK_0}\n
				snowman.tile = \"spike\"\n\ndef lock():\n    gate.locked = True\n\ndef raise_gate():\n    gate.up = True\n\ndef activate():\n    {BLANK_1}\n    {BLANK_2}\n    {BLANK_3}\n\nactivate()",
		opts,
		"level_8_function.py",
		"Lengkapi function dan urutannya:",
		true
	)
	logic_panel.open()

func _on_choice_run(choices: Array[String]) -> void:
	var tile_choice := choices[0]
	var call_order: Array[String] = [choices[1], choices[2], choices[3]]
	await _run_sequence(call_order, tile_choice)
	print("[Level8] urutan: ", call_order)

func _run_sequence(order: Array[String], tile_choice: String) -> void:
	for call in order:
		match call:
			"raise_gate()":
				gate.raise_up()     
			"lock()":
				gate.set_locked()
			"change_tile()":
				_change_tile(tile_choice)
		await get_tree().create_timer(0.3).timeout   # slight delay after every call
	gate.check_fall()

func _change_tile(choice: String) -> void:
	var spike_target: Vector2i
	var spike_keeps_alt: bool
	if choice == "spike.tile = \"snowman\"":
		spike_target = SNOWMAN_COORDS
		spike_keeps_alt = true
		# toggle: balik keadaan sekarang
		using_swapped = not using_swapped
		spike_zone_start.monitoring = not using_swapped
		spike_zone_swapped.monitoring = using_swapped
	else:   # platform
		spike_target = PLATFORM_COORDS
		spike_keeps_alt = false
		using_swapped = not using_swapped
		spike_zone_start.monitoring = not using_swapped
		spike_zone_swapped.monitoring = using_swapped
		
	var changes: Array = []
	for cell in spike_layer.get_used_cells():
		var atlas := spike_layer.get_cell_atlas_coords(cell)
		var alt := spike_layer.get_cell_alternative_tile(cell)
		if atlas == SPIKE_COORDS:
			var new_alt := alt if spike_keeps_alt else 0
			changes.append({"cell": cell, "coords": spike_target, "alt": new_alt})
		elif atlas == SNOWMAN_COORDS:
			changes.append({"cell": cell, "coords": SPIKE_COORDS, "alt": alt})
	for c in changes:
		spike_layer.set_cell(c["cell"], SOURCE_ID, c["coords"], c["alt"])

func _swap_tiles() -> void:
	var changes: Array = []

	for cell in spike_layer.get_used_cells():
		var atlas := spike_layer.get_cell_atlas_coords(cell)
		var alt := spike_layer.get_cell_alternative_tile(cell)   

		if atlas == SPIKE_COORDS:
			changes.append({"cell": cell, "coords": SNOWMAN_COORDS, "alt": alt})
		elif atlas == SNOWMAN_COORDS:
			changes.append({"cell": cell, "coords": SPIKE_COORDS, "alt": alt})

	for c in changes:
		spike_layer.set_cell(c["cell"], SOURCE_ID, c["coords"], c["alt"])

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		_show_victory()
		UserConfig.mark_cleared(8)
		print("[Level8] WIN")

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
	SceneTransition.change_scene("res://scenes/levels/level_9.tscn")
	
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
