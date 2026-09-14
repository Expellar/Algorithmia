extends Node2D

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform: AnimatableBody2D = $LogicPlatform
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel

var world_state: bool = true

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	# PLAYER yang masuk target zone = menang, bukan platform
	target_zone.body_entered.connect(_on_target_reached)

func _on_terminal_activated(_terminal: Node) -> void:
	logic_panel.open()

func _on_choice_run(chosen_text: String) -> void:
	var target_y := RuleEvaluator.evaluate(chosen_text, world_state)
	platform.move_to(target_y)
	print("[Main] platform moving to y=", target_y)

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		print("[Main] MENANG — player sampai target zone")
		win_announcement.visible = true
