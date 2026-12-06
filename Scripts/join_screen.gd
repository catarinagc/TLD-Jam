extends Control
signal closed

@onready var ready_editor: Button = $screen3/READY_editor
@onready var ready_writer: Button = $"screen3/READY-writer"
@export var screen_3: TextureRect
@onready var screen_1: TextureRect = $screen1
@onready var screen_2: TextureRect = $screen2

func _ready() -> void:
	Input.joy_connection_changed.connect(func(_d, _c): _refresh())
	visibility_changed.connect(func(): set_process_input(is_visible_in_tree()))
	set_process_input(is_visible_in_tree())

	for b in [ready_editor, ready_writer]:
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.toggled.connect(func(_on): _check_ready())
	_refresh()


func open() -> void:
	ready_editor.button_pressed = false
	ready_writer.button_pressed = false
	_refresh()
	show()


func _input(event: InputEvent) -> void:
	var joy_confirm = event is InputEventJoypadButton and event.pressed \
			and (event.button_index == JOY_BUTTON_START or event.button_index == JOY_BUTTON_A)
	var key_confirm = event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	var click = event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT

	# Screens 1 and 2: any input advances
	if not screen_3.visible:
		if joy_confirm or key_confirm or click:
			next_screen()
		return

	# Screen 3: each player readies up with their own input
	if joy_confirm:
		ready_editor.button_pressed = true
	elif key_confirm:
		ready_writer.button_pressed = true
	# Mouse clicks on the buttons are handled by the buttons themselves


func _check_ready() -> void:
	if ready_editor.button_pressed and ready_writer.button_pressed:
		_start()

#
#func _ready() -> void:
	#Input.joy_connection_changed.connect(func(_d, _c): _refresh())
	#visibility_changed.connect(func(): set_process_input(is_visible_in_tree()))
	#set_process_input(is_visible_in_tree())   # was false, see note below
	#ready_editor.toggle_mode = true
	#ready_writer.toggle_mode = true
	#ready_editor.focus_mode = Control.FOCUS_NONE
	#ready_writer.focus_mode = Control.FOCUS_NONE
	#_refresh()


#func _input(event: InputEvent) -> void:
	#var confirm := false
	#if event is InputEventJoypadButton and event.pressed:
		#confirm = event.button_index == JOY_BUTTON_START or event.button_index == JOY_BUTTON_A
	#elif event is InputEventKey and event.pressed and not event.echo:
		#confirm = event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]
	#elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		#confirm = true
#
	#if not confirm:
		#return
#
	#if not screen_3.visible:
		#next_screen()
	#elif ready_editor.button_pressed:
		#_start()
	#else:
		#_set_ready_buttons(true)

func _set_ready_buttons(active: bool) -> void:
	ready_editor.button_pressed = active
	ready_writer.button_pressed = active
	
#func open() -> void:
	#_refresh()
	#show()


func close() -> void:
	hide()
	closed.emit()

func _start() -> void:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return
	GameManager.assign_editor_controller(pads[0])
	GameManager.start_game()


func _refresh() -> void:
	var pads := Input.get_connected_joypads()
	
func next_screen():
	if screen_1.visible:
		screen_1.visible = false
		screen_2.visible = true
	elif screen_2.visible:
		screen_2.visible = false
		screen_3.visible = true
