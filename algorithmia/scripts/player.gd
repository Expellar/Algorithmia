extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ladder_detector: Area2D = $LadderDetector

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0
const CLIMB_SPEED = 120.0

var on_ladder: bool = false
var climbing: bool = false
var input_enabled: bool = true   # dimatikan saat panel terbuka

func _ready() -> void:
	ladder_detector.area_entered.connect(_on_ladder_entered)
	ladder_detector.area_exited.connect(_on_ladder_exited)

func _on_ladder_entered(area: Area2D) -> void:
	if area.is_in_group("ladder"):
		on_ladder = true

func _on_ladder_exited(area: Area2D) -> void:
	if area.is_in_group("ladder"):
		on_ladder = false
		climbing = false

# dipanggil panel lewat call_group saat buka/tutup
func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not enabled:
		velocity.x = 0
		climbing = false   # hentikan climbing juga saat input dimatikan

func _physics_process(delta: float) -> void:
	if input_enabled:
		# --- climbing ---
		if on_ladder and Input.is_action_pressed("jump"):
			climbing = true

		if climbing:
			velocity.y = -CLIMB_SPEED if Input.is_action_pressed("jump") else 0.0
		else:
			if not is_on_floor():
				velocity.y += GRAVITY * delta
			if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y = JUMP_VELOCITY

		# --- horizontal ---
		var direction = Input.get_axis("move_left", "move_right")
		velocity.x = direction * SPEED

		if direction < 0:
			anim.flip_h = true
		elif direction > 0:
			anim.flip_h = false

		# --- animation ---
		if direction != 0:
			anim.play("walk")
		else:
			anim.play("idle")
	else:
		# input dimatikan: hentikan gerak, tapi gravity tetap jalan
		velocity.x = 0
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		anim.play("idle")

	move_and_slide()
