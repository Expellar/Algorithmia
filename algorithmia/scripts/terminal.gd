extends Area2D

signal terminal_activated(terminal: Node)

@onready var prompt: Label = $CollisionShape2D/InteractPrompt

var player_in_range: bool = false

func _ready() -> void:
	prompt.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

@warning_ignore("unused_parameter")
func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and Input.is_action_just_pressed("interact"):
		emit_signal("terminal_activated", self)
		prompt.visible = false
