extends Control
## The editor plays on a controller: press A on it to claim the editor slot.
## The writer is always on the keyboard, so it needs no joining.
## Start (controller) or Enter (keyboard) begins once a controller has joined.

@export var editor_label: Label
@export var writer_label: Label
@export var hint_label: Label

var editor_device := -1


func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_A:
				# First controller to press A becomes the editor; others are ignored.
				if editor_device == -1:
					editor_device = event.device
					_refresh()
			JOY_BUTTON_B:
				if event.device == editor_device:
					editor_device = -1
					_refresh()
			JOY_BUTTON_START:
				if event.device == editor_device:
					_start()

	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
			_start()


func _start() -> void:
	if editor_device == -1:
		return
	GameManager.assign_editor_controller(editor_device)
	GameManager.start_game()


# If the editor's controller is unplugged, free the slot.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if not connected and device == editor_device:
		editor_device = -1
		_refresh()


func _refresh() -> void:
	if editor_device == -1:
		editor_label.text = "EDITOR (controller)\nPress A to join"
		hint_label.text = "Editor: press A on your controller"
	else:
		editor_label.text = "EDITOR (controller)\n%s" % Input.get_joy_name(editor_device)
		hint_label.text = "Press START on the controller or ENTER to begin  (B to leave)"

	writer_label.text = "WRITER (keyboard)\nArrows + Z X C V"
