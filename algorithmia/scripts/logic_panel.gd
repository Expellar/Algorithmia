extends Control

signal choice_run(chosen_text: String)

@onready var header: Label = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/CodeColumn/HeaderLabel
@onready var code_display: RichTextLabel = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/CodeColumn/CodeDisplay
@onready var choice_label: Label = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/ChoiceLabel
@onready var option_a: Button = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/OptionA
@onready var option_b: Button = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/OptionB
@onready var option_c: Button = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/OptionC
@onready var run_button: Button = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/RunButton

# hardcoded first for testing 
var code_template: String = "def d(button, platform):\n    if {BLANK}:\n        platform.move_to(target_y=200)\n    else:\n        platform.move_to(target_y=0)"
var options: Array[String] = [
	"button.is_pressed == True",
	"button.is_pressed == False",
	"10 > 50",
]

var chosen_text: String = ""   

func _ready() -> void:
	visible = false
	header.text = "level_1_ifelse.py"
	choice_label.text = "Select IF Condition:"

	option_a.text = options[0]
	option_b.text = options[1]
	option_c.text = options[2]

	option_a.pressed.connect(_on_option_chosen.bind(options[0]))
	option_b.pressed.connect(_on_option_chosen.bind(options[1]))
	option_c.pressed.connect(_on_option_chosen.bind(options[2]))
	run_button.pressed.connect(_on_run)

	_render_code()
	run_button.disabled = true   # guard: disabled if no option is picked

func open() -> void:
	visible = true

func close() -> void:
	visible = false

func _render_code() -> void:
	var blank_display: String
	if chosen_text == "":
		blank_display = "[bgcolor=#444488]          [/bgcolor]"   
	else:
		blank_display = "[color=#7EC699]%s[/color]" % chosen_text  

	var shown := code_template.replace("{BLANK}", blank_display)
	shown = shown.replace("def ", "[color=#569CD6]def [/color]")
	shown = shown.replace("if ", "[color=#C586C0]if [/color]")
	shown = shown.replace("else:", "[color=#C586C0]else:[/color]")

	code_display.text = "[code]" + shown + "[/code]"

func _on_option_chosen(text: String) -> void:
	chosen_text = text
	_render_code()                 # update the code live
	run_button.disabled = false   

func _on_run() -> void:
	if chosen_text == "":
		return
	emit_signal("choice_run", chosen_text)   
	close()
