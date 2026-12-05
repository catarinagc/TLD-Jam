class_name EditorArea
extends PlayArea

@export var slot: Control
@export var slot_image: TextureRect
@export var pop_scale := 1.3


func _ready() -> void:
	super._ready()
	stick_device = GameManager.editor_device
	
func _options_for(pick: PickData) -> Array[OptionData]:
	return pick.editor_options

func _reset_visuals(_total_picks: int) -> void:
	slot_image.texture = null
	slot.scale = Vector2.ONE
	slot.pivot_offset = slot.size / 2.0


func _pick_completed(_index: int, option: OptionData) -> void:
	slot_image.texture = option.texture

	# Little "pop" so the player sees the image land in its place.
	slot.scale = Vector2(pop_scale, pop_scale)
	var tween := create_tween()
	tween.tween_property(slot, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
