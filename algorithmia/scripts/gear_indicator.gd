extends Node2D

signal loop_finished(final_rotation: float)

@export var step_time: float = 0.3

# for level 4-5 rotating (may be used later in later stages)
@export var step_angle: float = 45.0

# for level 6 rotating gear with animation and energy (may be used later in later stages)
@export var strating_energy: int = 3
@export var step_height: float = 40.0
@export var move_direction: int = -1   #direction 1 for down -1 for up
@export var start_rotation: float = 0.0 

@onready var energy_icon: AnimatedSprite2D = $EnergyIcon
@onready var energy_count: Label = $EnergyCount
@onready var gear_sfx: AudioStreamPlayer = $AudioStreamPlayer

var is_running := false
var energy_leftover: int   

func _ready() -> void:
	energy_leftover = strating_energy

# func for level 4 and 5 (for loop)
func run_loop(times: int) -> void:
	if is_running:
		return
	is_running = true
	rotation_degrees = start_rotation
	for i in range(times):
		var target := rotation_degrees + step_angle
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "rotation_degrees", target, step_time)
		await tween.finished
		await get_tree().create_timer(0.2).timeout
	is_running = false
	loop_finished.emit(rotation_degrees)


# func for level 6 (while loop)
func run_while(batas: int, energy_used: int) -> void:
	if energy_leftover <= 0:   # guard action
		return
	if is_running:
		return
	is_running = true

	var gear: AnimatedSprite2D = $Gear
	var rope: AnimatableBody2D = $RopePlatform

	var energy := strating_energy
	_update_energy(energy)
	gear_sfx.play()
	gear.play("Active")
	var max_iter := 100
	var iter := 0
	while energy > batas and iter < max_iter:
		# moved rope 1 step
		var target_y := rope.position.y + (step_height * move_direction)
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.tween_property(rope, "position:y", target_y, step_time)
		await tween.finished

		energy -= energy_used
		_update_energy(energy)
		energy_leftover -= energy_used
		iter += 1

	gear.stop()
	gear_sfx.stop()
	gear.frame = 0
	is_running = false

func _update_energy(nilai: int) -> void:
	# update energy count label
	energy_count.text = str(nilai)
	# updates the energy icon via animation
	if nilai >= 3:
		energy_icon.frame = 0        # full
	elif nilai >= 1:
		energy_icon.frame = 1        # halved
	else:
		energy_icon.frame = 2        # empty

# for level 10
func rotate_one_step() -> void:
	var target := rotation_degrees + step_angle
	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees", target, step_time)
	await tween.finished
	
