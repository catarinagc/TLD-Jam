class_name ButtonIcons
extends Resource

@export_group("Controller arrows")
@export var pad_up: Texture2D
@export var pad_down: Texture2D
@export var pad_left: Texture2D
@export var pad_right: Texture2D

@export_group("Keyboard WASD")
@export var key_w: Texture2D
@export var key_s: Texture2D
@export var key_a: Texture2D
@export var key_d: Texture2D


func get_icon(button: int, scheme: int) -> Texture2D:
	var keyboard := scheme == Buttons.Scheme.KEYBOARD
	match button:
		JOY_BUTTON_DPAD_UP: return key_w if keyboard else pad_up
		JOY_BUTTON_DPAD_DOWN: return key_s if keyboard else pad_down
		JOY_BUTTON_DPAD_LEFT: return key_a if keyboard else pad_left
		JOY_BUTTON_DPAD_RIGHT: return key_d if keyboard else pad_right
	return null
