extends Control

@export var blur: ColorRect
@export var join_panel: Control
@export var settings_menu: Control
@export var start_button: Button
@export var settings_button: Button
@export var quit_button: Button
@export var blur_amount := 2.5
@export var blur_time := 0.2

var _menu_buttons: Array[Button] = []


func _ready() -> void:
	_menu_buttons = [start_button, settings_button, quit_button]
	start_button.pressed.connect(_on_start_clicked)
	settings_button.pressed.connect(_on_settings_clicked)
	quit_button.pressed.connect(_on_quit_clicked)
	#join_panel.closed.connect(_close_panel.bind(start_button))
	settings_menu.closed.connect(_close_panel.bind(settings_button))
	start_button.grab_focus()

func _on_start_clicked() -> void:
	#_open_panel(join_panel)
	GameManager.play_init_cutscene()


func _on_settings_clicked() -> void:
	_open_panel(settings_menu)


func _on_quit_clicked() -> void:
	get_tree().quit()


func _open_panel(panel: Control) -> void:
	for b in _menu_buttons:
		b.disabled = true
	panel.open()
	_blur_to(blur_amount, true)


func _close_panel(return_focus: Button) -> void:
	for b in _menu_buttons:
		b.disabled = false
	return_focus.grab_focus()
	_blur_to(0.0, false)


func _blur_to(target: float, show_it: bool) -> void:
	var mat := blur.material as ShaderMaterial
	var from: float = mat.get_shader_parameter("blur")
	if show_it:
		blur.show()
	var tween := create_tween()
	tween.tween_method(func(v: float): mat.set_shader_parameter("blur", v), from, target, blur_time)
	if not show_it:
		tween.tween_callback(blur.hide)
