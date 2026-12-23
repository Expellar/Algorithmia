extends CanvasLayer

signal tutorial_finished

@onready var slide_image: TextureRect = $Dimmer/SlideImage
@onready var next_button: Button = $Dimmer/NextButton
@onready var prev_button: Button = $Dimmer/PrevButton
@onready var page_label: Label = $Dimmer/PageLabel

# tutorial slide images
var slides: Array[Texture2D] = [
	preload("res://assets/tutorials/1.png"),
	preload("res://assets/tutorials/2.png"),
	preload("res://assets/tutorials/3.png"),
	preload("res://assets/tutorials/4.png"),
	preload("res://assets/tutorials/5.png"),
]

var current_slide: int = 0

func _ready() -> void:
	next_button.pressed.connect(_on_next)
	prev_button.pressed.connect(_on_prev)
	_show_slide()

func _show_slide() -> void:
	slide_image.texture = slides[current_slide]
	page_label.text = "%d / %d" % [current_slide + 1, slides.size()]
	# back button hidden on first slide
	prev_button.visible = current_slide > 0
	if current_slide == slides.size() - 1:
		next_button.text = "Start!"
	else:
		next_button.text = "Next ->"

func _finish() -> void:
	UserConfig.mark_tutorial_seen()
	tutorial_finished.emit()
	queue_free()

func _on_next() -> void:
	SfxManager.play("button_clicked")
	if current_slide < slides.size() - 1:
		current_slide += 1
		_show_slide()
	else:
		_finish()

func _on_prev() -> void:
	SfxManager.play("button_clicked")
	if current_slide > 0:
		current_slide -= 1
		_show_slide()
