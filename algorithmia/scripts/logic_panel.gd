extends Control

signal choice_run(choices: Array[String])  

@onready var header: Label = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/CodeColumn/HeaderLabel
@onready var code_display: RichTextLabel = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/CodeColumn/CodeDisplay
@onready var choice_label: Label = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/ChoiceLabel
@onready var choice_container: VBoxContainer = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/ChoiceContainer
@onready var run_button: Button = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/ChoiceColumn/RunButton
@onready var back_button: Button = $CenterContainer/PanelContainer/MarginContainer/HBoxContainer/BackButton

var code_template: String = ""
var blanks: Array = []            

func _ready() -> void:
	visible = false
	run_button.pressed.connect(_on_run)
	back_button.pressed.connect(_on_back)

func setup(template: String, blank_options: Array, title: String = "", prompt: String = "Pilih jawaban:") -> void:
	code_template = template
	header.text = title
	choice_label.text = prompt

	blanks.clear()
	for opts in blank_options:
		blanks.append({ "options": opts, "chosen": "" })

	_build_choice_ui()
	_render_code()
	run_button.disabled = true

func _build_choice_ui() -> void:
	for child in choice_container.get_children():
		child.queue_free()
	for blank_index in blanks.size():
		var group_label := Label.new()
		group_label.text = "Blank %d:" % (blank_index + 1)
		choice_container.add_child(group_label)
		for opt in blanks[blank_index]["options"]:
			var btn := Button.new()
			btn.text = opt
			btn.pressed.connect(_on_option_chosen.bind(blank_index, opt))
			choice_container.add_child(btn)

func open() -> void:
	visible = true
	get_tree().call_group("player", "set_input_enabled", false)

func close() -> void:
	visible = false
	get_tree().call_group("player", "set_input_enabled", true)

func _on_option_chosen(blank_index: int, chosen: String) -> void:
	blanks[blank_index]["chosen"] = chosen
	_render_code()
	_update_run_button()

func _render_code() -> void:
	var shown := code_template
	for i in blanks.size():
		var chosen: String = blanks[i]["chosen"]
		var display: String
		if chosen == "":
			display = "[bgcolor=#444488]______[/bgcolor]"
		else:
			display = "[color=#7EC699]%s[/color]" % chosen
		shown = shown.replace("{BLANK_%d}" % i, display)

	shown = shown.replace("def ", "[color=#569CD6]def [/color]")
	shown = shown.replace("if ", "[color=#C586C0]if [/color]")
	shown = shown.replace("else:", "[color=#C586C0]else:[/color]")
	shown = shown.replace(" and ", "[color=#C586C0] and [/color]")
	code_display.text = "[code]" + shown + "[/code]"

func _update_run_button() -> void:
	for blank in blanks:
		if blank["chosen"] == "":
			run_button.disabled = true
			return
	run_button.disabled = false

func _on_run() -> void:
	var choices: Array[String] = []
	for blank in blanks:
		if blank["chosen"] == "":
			return
		choices.append(blank["chosen"])
	choice_run.emit(choices)
	close()
	
func _on_back() -> void:
	close()   
