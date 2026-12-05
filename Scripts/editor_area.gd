class_name EditorArea
extends PlayArea

@export var slots_container: HBoxContainer
@export var slot_size := Vector2(180, 180)

var _slot_images: Array[TextureRect] = []


func _options_for(pick: PickData) -> Array[OptionData]:
	return pick.editor_options


func _reset_visuals(total_picks: int) -> void:
	for c in slots_container.get_children():
		slots_container.remove_child(c)
		c.queue_free()
	_slot_images.clear()

	for i in total_picks:
		var slot := PanelContainer.new()                 # the frame, visible even when empty
		slot.custom_minimum_size = slot_size
		slot.pivot_offset = slot_size / 2.0

		var image := TextureRect.new()
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		slot.add_child(image)

		slots_container.add_child(slot)
		_slot_images.append(image)


func _pick_completed(index: int, option: OptionData) -> void:
	var image := _slot_images[index]
	image.texture = option.texture

	# Little "pop" so the player sees the image land in its place.
	var slot := image.get_parent() as Control
	slot.scale = Vector2(1.3, 1.3)
	var tween := create_tween()
	tween.tween_property(slot, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
