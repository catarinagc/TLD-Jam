extends Control

@export var money_bar: TextureProgressBar
@export var morality_bar: TextureProgressBar
@export var start_delay := 0.8      # show the old values first
@export var anim_time := 1.2
@export var end_delay := 1.0
@export var skip_after := 1.0

var _done := false
var _age := 0.0


func _ready() -> void:
	money_bar.value = GameManager.prev_money
	morality_bar.value = GameManager.prev_morality

	await get_tree().create_timer(start_delay).timeout

	var tween := create_tween().set_parallel(true)
	tween.tween_property(money_bar, "value", GameManager.money, anim_time) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(morality_bar, "value", GameManager.morality, anim_time) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tween.finished

	await get_tree().create_timer(end_delay).timeout
	_finish()


func _process(delta: float) -> void:
	_age += delta


func _input(event: InputEvent) -> void:
	if _age < skip_after:
		return
	var is_a = event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A
	var is_key = event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	if is_a or is_key:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	GameManager.continue_after_bars()
