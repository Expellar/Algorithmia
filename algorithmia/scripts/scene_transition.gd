extends CanvasLayer

@onready var fade_rect: ColorRect = $ColorRect

func _ready() -> void:
	fade_rect.modulate.a = 0.0
	print("[SceneTransition] ready, fade_rect: ", fade_rect)

func change_scene(path: String, duration: float = 0.4) -> void:
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await tween.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	var tween2 := create_tween()
	tween2.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await tween2.finished
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func reload_scene(duration: float = 0.4) -> void:
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await tween.finished
	get_tree().reload_current_scene()
	await get_tree().process_frame
	var tween2 := create_tween()
	tween2.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await tween2.finished
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
