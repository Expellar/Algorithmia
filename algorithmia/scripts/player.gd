extends CharacterBody2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Horizontal movement
	var direction = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * SPEED
	
	if direction < 0:
		anim.flip_h = true
	elif direction > 0:
		anim.flip_h = false

	# Animation: walking if stop then idle
	if direction != 0:
		anim.play("walk")
	else:
		anim.play("idle")

	move_and_slide()
