extends Control

@onready var master_slider: HSlider = $MarginContainer/VBoxContainer/MasterRow/MasterVolume
@onready var master_value: Label = $MarginContainer/VBoxContainer/MasterRow/MasterValue
@onready var music_slider: HSlider = $MarginContainer/VBoxContainer/MusicRow/MusicVolume
@onready var music_value: Label = $MarginContainer/VBoxContainer/MusicRow/MusicValue
@onready var resolution_option: OptionButton = $MarginContainer/VBoxContainer/ResolutionOption
@onready var apply_button: Button = $MarginContainer/VBoxContainer/ApplyButton
@onready var sfx_slider: HSlider = $MarginContainer/VBoxContainer/SFXRow/SFXVolume
@onready var sfx_value: Label = $MarginContainer/VBoxContainer/SFXRow/SFXValue

const RESOLUTIONS := [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]

var is_loading := false   # prevent saving when setting UI values from config
var pending_resolution_index: int = 0

func _ready() -> void:
	_populate_resolutions()

	# set ui values from user config
	is_loading = true
	master_slider.value = UserConfig.get_master_volume()
	music_slider.value = UserConfig.get_music_volume()
	sfx_slider.value = UserConfig.get_sfx_volume()
	var res_index := UserConfig.get_resolution_index()
	if res_index >= 0 and res_index < resolution_option.item_count:
		resolution_option.select(res_index)
	_update_label(master_value, master_slider.value)
	_update_label(music_value, music_slider.value)
	_update_label(sfx_value, sfx_slider.value)
	is_loading = false

func _on_master_volume_value_changed(value: float) -> void:
	if is_loading:
		return
	UserConfig.set_master_volume(value)
	_update_label(master_value, value)

func _on_music_volume_value_changed(value: float) -> void:
	if is_loading:
		return
	UserConfig.set_music_volume(value)
	_update_label(music_value, value)

func _on_sfx_volume_value_changed(value: float) -> void:
	if is_loading:
		return
	UserConfig.set_sfx_volume(value)
	_update_label(sfx_value, value)

func _on_mute_toggled(toggled_on: bool) -> void:
	if is_loading:
		return
	UserConfig.set_muted(toggled_on)

func _update_label(label: Label, value: float) -> void:
	label.text = "%d%%" % round(value * 100.0)

func _on_back_button_pressed() -> void:
	SfxManager.play("button_clicked")
	queue_free()

func _populate_resolutions() -> void:
	resolution_option.clear()
	var screen_size := DisplayServer.screen_get_size()
	for res in RESOLUTIONS:
		# only display resolutions that fit the screen
		if res.x <= screen_size.x and res.y <= screen_size.y:
			resolution_option.add_item("%d x %d" % [res.x, res.y])

func _on_resolution_selected(index: int) -> void:
	if is_loading:
		return
	pending_resolution_index = index

func _on_apply_button_pressed() -> void:
	SfxManager.play("button_clicked")
	var res: Vector2i = RESOLUTIONS[pending_resolution_index]
	DisplayServer.window_set_size(res)
	var screen_size := DisplayServer.screen_get_size()
	@warning_ignore("integer_division")
	DisplayServer.window_set_position((screen_size - res) / 2)
	UserConfig.set_resolution_index(pending_resolution_index)
	print("[Settings] applied: ", res, " | actual: ", DisplayServer.window_get_size())
