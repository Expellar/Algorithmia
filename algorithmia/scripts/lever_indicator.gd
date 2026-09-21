extends Area2D

signal lever_changed(is_right: bool)

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var player_in_range: bool = false
var is_right: bool = true        
var animating: bool = false

func _ready() -> void:
	body_entered.connect(func(b): if b.is_in_group("player"): player_in_range = true)
	body_exited.connect(func(b): if b.is_in_group("player"): player_in_range = false)
	anim.animation_finished.connect(_on_anim_finished)

func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact") and not animating:
		_toggle()

func _toggle() -> void:
	animating = true
	is_right = not is_right
	var anim_name := "left-to-right" if is_right else "right-to-left"
	anim.play(anim_name)
	anim.frame = 0           
	lever_changed.emit(is_right)

func _on_anim_finished() -> void:
	print("[Lever] anim finished, is_right=", is_right)
	animating = false
