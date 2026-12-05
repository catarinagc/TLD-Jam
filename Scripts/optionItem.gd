class_name OptionItem
extends PanelContainer

@export var card_size := Vector2(200, 140)  
@export var overlay_size := Vector2(48, 48) 
@export var overlay_margin := 8.0  # distance from the card's top-right corner

@onready var image: TextureRect = $Image
@onready var word: Label = $Word
@export var image_size := Vector2(140, 100)

var _background: TextureRect
var _overlay: TextureRect
var _selected := false
var _taken := false


func _ready() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	custom_minimum_size = card_size
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = image_size
	image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	clip_contents = true
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_art_layers()



func _build_art_layers() -> void:
	_background = TextureRect.new()
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_SCALE      # fills the whole card
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.hide()
	add_child(_background)
	move_child(_background, 0)

	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)

	_overlay = TextureRect.new()
	_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.anchor_left = 1.0
	_overlay.anchor_right = 1.0
	_overlay.anchor_top = 0.0
	_overlay.anchor_bottom = 0.0
	_overlay.offset_left = -overlay_size.x - overlay_margin
	_overlay.offset_right = -overlay_margin
	_overlay.offset_top = overlay_margin
	_overlay.offset_bottom = overlay_margin + overlay_size.y
	_overlay.hide()
	layer.add_child(_overlay)


func setup(data: OptionData, default_background: Texture2D = null, default_overlay: Texture2D = null) -> void:
	image.texture = data.texture
	image.visible = data.texture != null
	word.text = data.text
	word.visible = data.text != ""

	var background := data.card_background if data.card_background else default_background
	_background.texture = background
	_background.visible = data.text != "" and background != null
	if _background.visible:
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())   # let the art fill the card
		word.add_theme_color_override("font_outline_color", Color.BLACK)
		word.add_theme_constant_override("outline_size", 6)         # keeps the word readable

	var overlay := data.overlay if data.overlay else default_overlay
	_overlay.texture = overlay
	_overlay.visible = data.texture != null and overlay != null

	_refresh()


func set_selected(on: bool) -> void:
	_selected = on
	_refresh()


func set_taken(on: bool) -> void:
	_taken = on
	_refresh()


func _refresh() -> void:
	if _taken:
		modulate = Color(0.35, 0.35, 0.35, 0.7)
	elif _selected:
		modulate = Color(1.0, 1.0, 0.5)
	else:
		modulate = Color(0.75, 0.75, 0.75)
