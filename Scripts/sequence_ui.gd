class_name SequenceUI
extends HBoxContainer

signal completed
signal failed

@export var icons: ButtonIcons
var sequence: Array[JoyButton] = []
var index := 0
var label_scheme: int = Buttons.Scheme.CONTROLLER

@export var cap_size := 64.0 # size of each button square
@export var cap_font_size := 28
@export var icon_size := Vector2(48, 48)
@export var icon_gap := 4

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", icon_gap)
	custom_minimum_size.y = icon_size.y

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
		_refresh()
	else:
		failed.emit()
		createNewSequence()
		_flash_fail()


func createNewSequence() -> void:
	var length := sequence.size()
	var fresh := Buttons.random_sequence(length)

	# Avoid getting the exact same sequence again (only possible to avoid when length > 1).
	var tries := 0
	while length > 1 and fresh == sequence and tries < 10:
		fresh = Buttons.random_sequence(length)
		tries += 1

	sequence = fresh
	index = 0
	_rebuild()


func _clear_caps() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()


func _rebuild() -> void:
	_clear_caps()

	for b in sequence:
		var tex := icons.get_icon(b, label_scheme) if icons else null
		var item: Control
		if tex:
			var rect := TextureRect.new()
			rect.texture = tex
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			item = rect
		else:
			var label := Label.new()
			label.text = Buttons.label_for(b, label_scheme)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", cap_font_size)
			item = label

		item.custom_minimum_size = icon_size
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(item)
	_refresh()


func _refresh() -> void:
	for i in get_child_count():
		var cap := get_child(i) as Control
		if i < index:
			cap.modulate = Color(1, 1, 1, 0.20)         # done
		elif i == index:
			cap.modulate = Color.WHITE                  # press this one
		else:
			cap.modulate = Color(1, 1, 1, 0.45)        # upcoming


func _flash_fail() -> void:
	modulate = Color(1.0, 0.3, 0.3)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.25)
