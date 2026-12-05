class_name WriterArea
extends PlayArea

@export var page: TextureRect
@export var blank_label: Label
@export var blank_placeholder := "_____"
@export var page_hold := 0.8 
@export var page_fade := 0.3


func _options_for(pick: PickData) -> Array[OptionData]:
	return pick.writer_options

func _reset_visuals(_total_picks: int) -> void:
	page.hide()

func _show_pick(pick: PickData, _index: int) -> void:
	page.texture = pick.page_texture
	blank_label.text = blank_placeholder
	_place_blank(pick.blank_position)
	page.modulate.a = 0.0
	page.show()
	create_tween().tween_property(page, "modulate:a", 1.0, page_fade)

func _pick_completed(_index: int, option: OptionData) -> void:
	blank_label.text = option.text                    # the word fills the empty spot
	await get_tree().create_timer(page_hold).timeout

	var tween := create_tween()                       # then the page disappears
	tween.tween_property(page, "modulate:a", 0.0, page_fade)
	await tween.finished
	page.hide()

func _place_blank(pos: Vector2) -> void:
	blank_label.anchor_left = pos.x
	blank_label.anchor_right = pos.x
	blank_label.anchor_top = pos.y
	blank_label.anchor_bottom = pos.y
	blank_label.offset_left = 0
	blank_label.offset_right = 0
	blank_label.offset_top = 0
	blank_label.offset_bottom = 0
	blank_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	blank_label.grow_vertical = Control.GROW_DIRECTION_BOTH
