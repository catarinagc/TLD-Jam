class_name SequenceUI
extends HBoxContainer

signal completed
signal failed

var sequence: Array[JoyButton] = []
var index := 0
var label_scheme: int = Buttons.Scheme.CONTROLLER

@export var cap_size := 64.0 # size of each button square
@export var cap_font_size := 28

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	custom_minimum_size.y = cap_size + 8

func start(new_sequence: Array[JoyButton], scheme: int) -> void:
	sequence = new_sequence
	label_scheme = scheme
	index = 0
	show()
	_rebuild()

func cancel() -> void:
	sequence = []
	index = 0
	_clear_caps()


func press(button: JoyButton) -> void:
	if sequence.is_empty():
		return
	if button == sequence[index]:
		index += 1
		if index >= sequence.size():
			completed.emit()
			return
	else:
		index = 0
		failed.emit()
		_flash_fail()
	_refresh()


func _clear_caps() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()


func _rebuild() -> void:
	_clear_caps()

	for b in sequence:
		var cap := PanelContainer.new()
		cap.custom_minimum_size = Vector2(cap_size, cap_size)
		var label := Label.new()
		label.text = Buttons.label_for(b, label_scheme)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", cap_font_size)
		cap.add_child(label)
		add_child(cap)
	_refresh()


func _refresh() -> void:
	for i in get_child_count():
		var cap := get_child(i) as Control
		if i < index:
			cap.modulate = Color(0.4, 1.0, 0.4)        # done
		elif i == index:
			cap.modulate = Color.WHITE                  # press this one
		else:
			cap.modulate = Color(1, 1, 1, 0.45)        # upcoming


func _flash_fail() -> void:
	modulate = Color(1.0, 0.3, 0.3)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.25)
