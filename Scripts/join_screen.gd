extends Control

signal closed

@export var status_label: Label
@export var writer_label: Label
@export var hint_label: Label
@export var back_button: Button


func _ready() -> void:
	Input.joy_connection_changed.connect(func(_d, _c): _refresh())
	back_button.pressed.connect(close)
	visibility_changed.connect(func(): set_process_input(is_visible_in_tree()))
	set_process_input(false)
	_refresh()


func open() -> void:
	_refresh()
	show()


func close() -> void:
	hide()
	closed.emit()


func _input(event: InputEvent) -> void:
	var start := false
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_START or event.button_index == JOY_BUTTON_A:
			start = true
		elif event.button_index == JOY_BUTTON_B:
			close()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ENTER, KEY_KP_ENTER: start = true
			KEY_ESCAPE: close()
	if start:
		_start()


func _start() -> void:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return
	GameManager.assign_editor_controller(pads[0])
	GameManager.play_init_cutscene()


func _refresh() -> void:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		status_label.text = "EDITOR (controller)\nPlug in a controller"
		hint_label.text = "Waiting for a controller...   (B / ESC to go back)"
	else:
		status_label.text = "EDITOR (controller)\n%s" % Input.get_joy_name(pads[0])
		hint_label.text = "Press START or ENTER to begin   (B / ESC to go back)"
	writer_label.text = "WRITER (keyboard)\nArrows + WASD + SPACE"
