extends Area2D

@export var bounce_force: float = 800

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	anim.animation_finished.connect(_on_anim_finished)
	anim.frame = 0       
	anim.pause()

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.velocity.y = -bounce_force
		anim.play("activated")     

func _on_anim_finished() -> void:
	anim.frame = 0        
	anim.pause()
