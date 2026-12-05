class_name WriterArea
extends PlayArea


@export var blank_placeholder := "_____"
@export var filled_color := Color(0.05, 0.15, 0.55)   # color of the typed word
@export var text_color := Color(0.1, 0.1, 0.1)
@export var page_hold := 0.8
@export var page_fade := 0.3
@export var type_speed := 0.05                         # seconds per letter
@export_range(0.02, 0.15) var font_height_ratio := 0.045
@export var charset := "abcdefghijklmnopqrstuvwxyz"
@export var word_length := Vector2i(2, 8)      # min, max characters per fake word
@export var words_before := Vector2i(14, 22)   # min, max fake words before the gap
@export var words_after := Vector2i(10, 16)    # min, max fake words after the gap

@export var page_text: RichTextLabel
@export var max_font_size := 48
@export var min_font_size := 8
@export_range(0.5, 1.0) var fill_limit := 0.9 

var _before := ""
var _after := ""


func _ready() -> void:
	super._ready()
	page_text.resized.connect(_fit_font)
	page_text.bbcode_enabled = true
	page_text.scroll_active = false
	page_text.fit_content = false
	page_text.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY   # fake words can't overflow sideways
	page_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_text.add_theme_color_override("default_color", text_color)

func _options_for(pick: PickData) -> Array[OptionData]:
	return pick.writer_options

func _reset_visuals(_total_picks: int) -> void:
	page_text.text = ""

func _show_pick(pick: PickData, _index: int) -> void:
	_before = _random_text(randi_range(words_before.x, words_before.y))
	_after = _random_text(randi_range(words_after.x, words_after.y))
	_render(blank_placeholder, false)
	_fit_font()

	page_text.modulate.a = 0.0
	create_tween().tween_property(page_text, "modulate:a", 1.0, page_fade)

func _pick_completed(_index: int, option: OptionData) -> void:
	var word := option.text.replace("[", "[lb]")
	for i in range(1, word.length() + 1):
		_render(word.substr(0, i), true)
		await get_tree().create_timer(type_speed).timeout

	await get_tree().create_timer(page_hold).timeout

	var tween := create_tween()
	tween.tween_property(page_text, "modulate:a", 0.0, page_fade)
	await tween.finished
	page_text.text = ""

func _fit_font() -> void:
	# Start big and shrink until the text fits inside the box.
	var px := max_font_size
	while px > min_font_size:
		page_text.add_theme_font_size_override("normal_font_size", px)
		page_text.add_theme_font_size_override("bold_font_size", px)
		if page_text.get_content_height() <= page_text.size.y * fill_limit:
			break
		px -= 1

func _random_text(word_count: int) -> String:
	var words := PackedStringArray()
	for i in word_count:
		var w := ""
		for j in randi_range(word_length.x, word_length.y):
			w += charset[randi() % charset.length()]
		words.append(w)
	return " ".join(words)


func _render(gap: String, filled: bool) -> void:
	var gap_bbcode := gap
	if filled:
		gap_bbcode = "[color=#%s][b]%s[/b][/color]" % [filled_color.to_html(false), gap]
	page_text.text = "%s %s %s" % [_before, gap_bbcode, _after]
