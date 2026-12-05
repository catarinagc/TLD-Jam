class_name PlayArea
extends Control
## Base script for the editor's and the writer's play areas (EditorArea and WriterArea extend it).
## Handles what both share: moving a cursor over the options, confirming one, playing the
## button sequence, scoring, and moving on to the next pick.
## Receives buttons from RoundManager through handle_button().
##
## A round is a list of picks. In each pick the player chooses ONE option and completes its
## sequence. After the last pick, all_picks_done is emitted and the area locks itself.
##
## Subclasses override these hooks:
##   _options_for(pick)              which options this player chooses from
##   _reset_visuals(total_picks)     round starts: prepare / clear the area
##   _show_pick(pick, index)         a new pick begins (e.g. show its page)
##   _pick_completed(index, option)  awaited after a correct sequence: play the reward animation
##   _finish_visuals()               all picks are done

signal all_picks_done

enum State { LOCKED, SELECTING, SEQUENCE }

@export var option_item_scene: PackedScene
var label_scheme: int = Buttons.Scheme.CONTROLLER
@export var stage_delay := 0.3

@export_group("Card art (defaults)")
@export var default_card_background: Texture2D
@export var default_overlay: Texture2D

@export_group("Scene references")
@export var grid: GridContainer
@export var sequence_ui: SequenceUI

var state := State.LOCKED
var score := 0
var cursor := 0
var pick_index := 0
var picks: Array[PickData] = []
var options: Array[OptionData] = []

var _items: Array[OptionItem] = []
var _current := -1
var _done := false
var _token := 0 


func _ready() -> void:
	sequence_ui.completed.connect(_on_sequence_completed)

func _options_for(_pick: PickData) -> Array[OptionData]:
	return []

func _reset_visuals(_total_picks: int) -> void:
	pass

func _show_pick(_pick: PickData, _index: int) -> void:
	pass

func _pick_completed(_index: int, _option: OptionData) -> void:
	await get_tree().process_frame

func _finish_visuals() -> void:
	pass


func begin_round(new_picks: Array[PickData]) -> void:
	_token += 1
	picks = new_picks
	pick_index = 0
	score = 0
	_done = false
	state = State.LOCKED
	sequence_ui.cancel()

	_reset_visuals(picks.size())
	if picks.is_empty():
		_clear_grid()
		return
	_load_pick()


func unlock() -> void:
	if _done or picks.is_empty():
		return
	state = State.SELECTING
	_update_cursor()


func lock() -> void:
	_token += 1
	state = State.LOCKED
	sequence_ui.cancel()


func handle_button(button: JoyButton) -> void:
	match state:
		State.SELECTING:
			match button:
				JOY_BUTTON_DPAD_LEFT: _move_cursor(-1, 0)
				JOY_BUTTON_DPAD_RIGHT: _move_cursor(1, 0)
				JOY_BUTTON_DPAD_UP: _move_cursor(0, -1)
				JOY_BUTTON_DPAD_DOWN: _move_cursor(0, 1)
				JOY_BUTTON_A: _confirm()
		State.SEQUENCE:
			sequence_ui.press(button)

func _load_pick() -> void:
	_clear_grid()
	cursor = 0
	_current = -1

	var pick := picks[pick_index]
	options.assign(_options_for(pick))
	if options.is_empty():
		push_error("%s: pick %d has no options" % [name, pick_index + 1])

	for data in options:
		var item := option_item_scene.instantiate() as OptionItem
		grid.add_child(item)
		item.setup(data, default_card_background, default_overlay)
		_items.append(item)

	_show_pick(pick, pick_index)
	_update_cursor()


func _clear_grid() -> void:
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	_items.clear()


func _next_pick() -> void:
	pick_index += 1

	if pick_index >= picks.size():
		_done = true
		state = State.LOCKED
		_clear_grid()
		_finish_visuals()
		all_picks_done.emit()
		return

	_load_pick()
	state = State.SELECTING




@warning_ignore("integer_division")
func _move_cursor(dx: int, dy: int) -> void:
	var cols := grid.columns
	var target := cursor + dx + dy * cols
	if target < 0 or target >= _items.size():
		return
	if dx != 0 and target / cols != cursor / cols:
		return
	cursor = target
	_update_cursor()


func _confirm() -> void:
	if _items.is_empty():
		return
	_current = cursor
	state = State.SEQUENCE 
	var length := options[cursor].sequence_length
	if length < 1:
		push_warning("%s: option '%s' has Sequence Length %d, using 1" % [name, options[cursor].text, length])
		length = 1
	sequence_ui.start(Buttons.random_sequence(length), label_scheme)


func _on_sequence_completed() -> void:
	var option := options[_current]
	var token := _token

	score += option.value
	sequence_ui.cancel()
	state = State.LOCKED
	_clear_grid()

	await _pick_completed(pick_index, option)       # reward animation (subclass)
	if token != _token:
		return                                       # the round ended while animating
	await get_tree().create_timer(stage_delay).timeout
	if token != _token:
		return
	_next_pick()


func _update_cursor() -> void:
	for i in _items.size():
		_items[i].set_selected(i == cursor)
