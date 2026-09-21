extends AnimatableBody2D

var start_position: Vector2
var start_rotation: float

func _ready() -> void:
	start_position = position
	start_rotation = rotation_degrees

func move_to(target_y: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", target_y, 0.5)

func rotate_to(angle_degrees: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees", angle_degrees, 0.5)

func open_bridge() -> void:
	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees", -182.5, 0.5)   
	tween.tween_property(self, "position:y", 500, 0.5)          

func reset() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position", start_position, 0.3)
	tween.parallel().tween_property(self, "rotation_degrees", start_rotation, 0.3)
