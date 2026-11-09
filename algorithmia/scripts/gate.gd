extends Node2D

@export var raise_height: float = 100.0
@export var raise_time: float = 0.5
@export var fall_time: float = 0.25        # fall faster than raise

@onready var gear: AnimatedSprite2D = $Gear        
@onready var rope: AnimatableBody2D = $RopePlatform
@onready var lock_sprite: AnimatedSprite2D = $Lock

var rope_start_y: float
var is_up: bool = false
var is_locked: bool = false

func _ready() -> void:
	rope_start_y = rope.position.y
	lock_sprite.play("Locked")
	lock_sprite.stop()
	lock_sprite.frame = 0

func raise_up() -> void:
	if is_locked:
		return
	is_up = true
	gear.play("Active")
	var tween := create_tween()
	tween.tween_property(rope, "position:y", rope_start_y - raise_height, raise_time)
	await tween.finished
	gear.stop()

func check_fall() -> void:
	if is_up and not is_locked:
		await _fall_down()

func _fall_down() -> void:
	gear.play("Active")
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(rope, "position:y", rope_start_y, fall_time)
	await tween.finished
	gear.stop()
	is_up = false

# lock(): lock gate position
func set_locked() -> void:
	is_locked = true
	lock_sprite.play("Locked")   # animasi mengunci
	
