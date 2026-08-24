extends Control

@onready var master_slider: HSlider = $MarginContainer/VBoxContainer/MasterRow/MasterVolume
@onready var master_value: Label = $MarginContainer/VBoxContainer/MasterRow/MasterValue
@onready var music_slider: HSlider = $MarginContainer/VBoxContainer/MusicRow/MusicVolume
@onready var music_value: Label = $MarginContainer/VBoxContainer/MusicRow/MusicValue

func _ready() -> void:
	master_slider.value_changed.connect(_on_master_volume_value_changed)
	music_slider.value_changed.connect(_on_music_volume_value_changed)

	_update_label(master_value, master_slider.value)
	_update_label(music_value, music_slider.value)
	
func _on_master_volume_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	_update_label(master_value, value)

func _on_music_volume_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	_update_label(music_value, value)
	
func _on_mute_toggled(toggled_on: bool) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus, toggled_on)

func _update_label(label: Label, value: float) -> void:
	label.text = "%d%%" % round(value * 100.0)


func _on_back_button_pressed() -> void:
	queue_free()
