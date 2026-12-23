extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ladder_detector: Area2D = $LadderDetector

var bounce_velocity: Vector2 = Vector2.ZERO
var is_bouncing: bool = false   # true while launched by a trampoline, until landing

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0
const CLIMB_SPEED = 120.0

var on_ladder: bool = false
var climbing: bool = false
var input_enabled: bool = true   # when terminal is opened all player movement will be disabled
var auto_walking: bool = false

func _ready() -> void:
	ladder_detector.area_entered.connect(_on_ladder_entered)
	ladder_detector.area_exited.connect(_on_ladder_exited)

# called by the trampoline, launches the player in the given direction
func apply_bounce(force: Vector2) -> void:
	velocity = force
	is_bouncing = true

func _on_ladder_entered(area: Area2D) -> void:
	if area.is_in_group("ladder"):
		on_ladder = true

func _on_ladder_exited(area: Area2D) -> void:
	if area.is_in_group("ladder"):
		on_ladder = false
		climbing = false

# called by the panel via call_group when opening/closing
func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not enabled:
		velocity.x = 0
		climbing = false

func set_auto_walk(enabled: bool) -> void:
	auto_walking = enabled

func _physics_process(delta: float) -> void:
	# gravity always applies while airborne
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		
	# auto-walk ignore player input (cinematic scene for checkpoint)
	if auto_walking:
		velocity.x = SPEED
		anim.flip_h = false
		anim.play("walk")
		move_and_slide()
		return
		
	# bounce state: player preserve momentum, will decay 
	if is_bouncing:
		# input nudges the player slightly but does not override momentum
		var dir := Input.get_axis("move_left", "move_right") if input_enabled else 0.0
		velocity.x += dir * SPEED * delta * 3.0
		# horizontal momentum decays gradually
		velocity.x = move_toward(velocity.x, 0.0, SPEED * delta)

		# bounce state will end after horizontal movement has decayed
		# this let player keep sliding even on platform
		if abs(velocity.x) < 10:
			is_bouncing = false

		move_and_slide()
		return

	# --- normal control ---
	if input_enabled:
		# climbing
		if on_ladder and Input.is_action_pressed("jump"):
			climbing = true

		if climbing:
			velocity.y = -CLIMB_SPEED if Input.is_action_pressed("jump") else 0.0
		else:
			if Input.is_action_just_pressed("jump") and is_on_floor():
				SfxManager.play("player_jump")
				velocity.y = JUMP_VELOCITY

		# horizontal
		var direction = Input.get_axis("move_left", "move_right")
		velocity.x = direction * SPEED

		if direction < 0:
			anim.flip_h = true
		elif direction > 0:
			anim.flip_h = false

		# animation
		if direction != 0:
			anim.play("walk")
		else:
			anim.play("idle")
	else:
		# any input is cut off
		velocity.x = 0
		anim.play("idle")

	move_and_slide()
