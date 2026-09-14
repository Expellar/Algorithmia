extends Node2D

@onready var terminal: Area2D = $Terminal
@onready var logic_panel: Control = $UILayer/LogicPanel
@onready var platform: AnimatableBody2D = $LogicPlatform
@onready var hud: CanvasLayer = $Hud
@onready var target_zone: Area2D = $TargetZone
@onready var win_announcement: Label = $TargetZone/WinLabel

var world_state: bool = true

const PLATFORM_Y_BENAR := 0.0    
const PLATFORM_Y_SALAH := 0.0    

func _ready() -> void:
	terminal.terminal_activated.connect(_on_terminal_activated)
	logic_panel.choice_run.connect(_on_choice_run)
	if hud.has_method("set_level_name"):
		hud.set_level_name("Level 1 — If-Else")

func _on_terminal_activated(_terminal: Node) -> void:
	logic_panel.open()

func _on_choice_run(chosen_text: String) -> void:
	var target_y := RuleEvaluator.evaluate(chosen_text, world_state)
	platform.move_to(target_y)
	print("[Level1] platform -> y=", target_y)

func _on_target_reached(body: Node) -> void:
	if body.is_in_group("player"):
		print("[Main] MENANG — player sampai target zone")
		win_announcement.visible = true
