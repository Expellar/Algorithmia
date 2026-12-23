extends Area2D

signal terminal_activated(terminal: Node)

@onready var prompt: Label = $CollisionShape2D/InteractPrompt

var player_in_range: bool = false
var prompt_tween: Tween = null
var prompt_start_y: float

func _ready() -> void:
	prompt.visible = false
	prompt.scale = Vector2.ZERO
	prompt.modulate.a = 0.0
	prompt.pivot_offset = prompt.size / 2   # grow from center
	prompt_start_y = prompt.position.y       # remember resting position
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		_show_prompt()

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		_hide_prompt()

# pop in: scale up with bounce, fade in, and float up slightly
func _show_prompt() -> void:
	if prompt_tween != null and prompt_tween.is_valid():
		prompt_tween.kill()
	prompt.visible = true
	prompt.position.y = prompt_start_y + 10   # start a bit lower
	prompt_tween = create_tween()
	prompt_tween.set_parallel(true)
	prompt_tween.tween_property(prompt, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	prompt_tween.tween_property(prompt, "modulate:a", 1.0, 0.2)
	prompt_tween.tween_property(prompt, "position:y", prompt_start_y, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# pop out: shrink + fade
func _hide_prompt() -> void:
	if prompt_tween != null and prompt_tween.is_valid():
		prompt_tween.kill()
	prompt_tween = create_tween()
	prompt_tween.set_parallel(true)
	prompt_tween.tween_property(prompt, "scale", Vector2.ZERO, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	prompt_tween.tween_property(prompt, "modulate:a", 0.0, 0.15)
	await prompt_tween.finished
	prompt.visible = false

@warning_ignore("unused_parameter")
func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and Input.is_action_just_pressed("interact"):
		emit_signal("terminal_activated", self)
		_hide_prompt()
