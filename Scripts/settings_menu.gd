extends Control

signal closed

const SAVE_PATH := "user://settings.cfg"

@export var volume_slider: HSlider
@export var fullscreen_check: CheckButton
@export var close_button: Button


func _ready() -> void:
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01

	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	volume_slider.value = cfg.get_value("audio", "master", 0.8)
	fullscreen_check.button_pressed = cfg.get_value("video", "fullscreen", false)
	_apply_volume(volume_slider.value)
	_apply_fullscreen(fullscreen_check.button_pressed)

	volume_slider.value_changed.connect(_apply_volume)
	fullscreen_check.toggled.connect(_apply_fullscreen)
	close_button.pressed.connect(close)


func open() -> void:
	show()
	volume_slider.grab_focus()


func close() -> void:
	_save()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _apply_volume(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	AudioServer.set_bus_mute(0, value <= 0.001)


func _apply_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", volume_slider.value)
	cfg.set_value("video", "fullscreen", fullscreen_check.button_pressed)
	cfg.save(SAVE_PATH)
