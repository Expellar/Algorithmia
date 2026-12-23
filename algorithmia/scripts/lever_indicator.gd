extends Area2D



@export var start_right: bool = true      # starting position: false = left (inactive)
@export var use_timer: bool = false       # if true, lever turns off by itself after timer_duration
@export var timer_duration: float = 5.0   # seconds before auto-off (only if use_timer)

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer_label: Label = $Timer   # the countdown display (only used with timer)

var player_in_range: bool = false
var is_right: bool = true
var animating: bool = false
var locked: bool = false

# timer state
var time_left: float = 0.0
var counting_down: bool = false

signal lever_changed(is_right: bool)

func _ready() -> void:
	body_entered.connect(func(b): if b.is_in_group("player"): player_in_range = true)
	body_exited.connect(func(b): if b.is_in_group("player"): player_in_range = false)
	anim.animation_finished.connect(_on_anim_finished)

	# set starting state from export, and show the matching frame
	is_right = start_right
	_show_resting_frame()
	_update_color() 
	# hide the timer label unless the lever is on with a timer
	if timer_label:
		timer_label.visible = false

func _process(delta: float) -> void:
	if locked:
		return  
		
	if player_in_range and Input.is_action_just_pressed("interact") and not animating:
		_toggle()

	# countdown while active (timer mode only: level 10/stage 3)
	if counting_down:
		time_left -= delta
		if timer_label:
			timer_label.text = str(ceil(time_left))
		if time_left <= 0.0:
			_auto_off()

func _toggle() -> void:
	SfxManager.play("lever_toggled")
	animating = true
	is_right = not is_right
	var anim_name := "left-to-right" if is_right else "right-to-left"
	anim.play(anim_name)
	anim.frame = 0
	lever_changed.emit(is_right)
	_update_color() 
	print("[Lever] toggle, is_right=", is_right, " use_timer=", use_timer, " timer_label=", timer_label)
	if use_timer:
		if is_right:
			_start_countdown()
			print("[Lever] countdown started, time_left=", time_left)
		else:
			_stop_countdown()

func _start_countdown() -> void:
	counting_down = true
	time_left = timer_duration
	if timer_label:
		timer_label.visible = true

func _stop_countdown() -> void:
	counting_down = false
	if timer_label:
		timer_label.visible = false

# lever turns off by itself when the timer runs out
func _auto_off() -> void:
	is_right = false
	_stop_countdown()
	anim.play("right-to-left")
	lever_changed.emit(false)
	_update_color()

func _on_anim_finished() -> void:
	animating = false

# show the lever at rest in the correct position (no animation)
func _show_resting_frame() -> void:
	if is_right:
		anim.animation = "left-to-right"   # ends on the right
	else:
		anim.animation = "right-to-left"   # ends on the left
	anim.frame = 2   # last frame (resting pose) — adjust if your anim has different frame count
	anim.pause()

func lock_on() -> void:
	is_right = true
	counting_down = false
	locked = true
	if timer_label:
		timer_label.visible = false
		

func _update_color() -> void:
	if is_right:
		anim.modulate = Color(0.5, 1.0, 0.5)   # green when on
	else:
		anim.modulate = Color(1.0, 0.5, 0.5)   # red when off
