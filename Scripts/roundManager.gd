class_name RoundManager
extends Node
enum State { IDLE, PLAYING, ENDING }

signal state_changed(new_state: State)
signal time_changed(seconds_left: float)
signal round_started(data: RoundData)

@export_group("Scene references")
@export var editor_area: PlayArea
@export var writer_area: PlayArea
@export var title_label: Label
@export var timer_label: Label

@export_group("Timing")
@export var end_delay := 1.0
@export var end_early_when_both_done := false

var state := State.IDLE
var time_left := 0.0

var _editor_done := false
var _writer_done := false


func _ready() -> void:
	editor_area.all_picks_done.connect(func(): _editor_done = true; _check_early_finish())
	writer_area.all_picks_done.connect(func(): _writer_done = true; _check_early_finish())
	await get_tree().process_frame
	_start_round()

func _start_round() -> void:
	var data := GameManager.next_round()

	if data.picks.is_empty():
		push_error("RoundManager: round '%s' has no picks" % data.title)

	editor_area.label_scheme = Buttons.Scheme.CONTROLLER
	writer_area.label_scheme = Buttons.Scheme.KEYBOARD

	title_label.text = data.title
	editor_area.begin_round(data.picks)
	writer_area.begin_round(data.picks)
	_update_timer_label(data.duration)
	round_started.emit(data)

	time_left = data.duration
	editor_area.unlock()
	writer_area.unlock()
	_set_state(State.PLAYING)


func _end_round() -> void:
	if state != State.PLAYING:
		return
	_set_state(State.ENDING)

	editor_area.lock() 
	writer_area.lock()
	await get_tree().create_timer(end_delay).timeout
	GameManager.finish_round(editor_area.score, writer_area.score)


func _check_early_finish() -> void:
	if end_early_when_both_done and _editor_done and _writer_done:
		_end_round()
	elif _editor_done or _writer_done:
		_end_round()

func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	time_left = maxf(time_left - delta, 0.0)
	time_changed.emit(time_left)
	_update_timer_label(time_left)
	if time_left <= 0.0:
		_end_round()

func _input(event: InputEvent) -> void:
	if state != State.PLAYING:
		return

	if event is InputEventJoypadButton and event.pressed:
		if event.device == GameManager.editor_device:
			editor_area.handle_button(event.button_index)

	elif event is InputEventKey and event.pressed and not event.echo:
		if Buttons.KEY_TO_BUTTON.has(event.physical_keycode):
			writer_area.handle_button(Buttons.KEY_TO_BUTTON[event.physical_keycode])

func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(new_state)

func _update_timer_label(seconds: float) -> void:
	if timer_label:
		timer_label.text = str(ceili(seconds))
