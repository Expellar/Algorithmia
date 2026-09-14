extends AnimatableBody2D

var start_position: Vector2

func _ready() -> void:
	start_position = position

func move_to(target_y: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", target_y, 0.5)

func reset() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position", start_position, 0.3)
