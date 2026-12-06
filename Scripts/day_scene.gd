extends Control

@export var animation_player: AnimationPlayer
@export var animation_name := "intro"
@export var duration := 5.0
@export var skip_after := 1.0

var _done := false
var _age := 0.0


func _ready() -> void:
	if animation_player and animation_player.has_animation(animation_name):
		animation_player.play(animation_name)
		await animation_player.animation_finished
	_finish()


func _process(delta: float) -> void:
	_age += delta


func _input(event: InputEvent) -> void:
	#if _age < skip_after:
		#return
	#var is_a = event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A
	#var is_key = event is InputEventKey and event.pressed and not event.echo \
			#and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	#if is_a or is_key:
		#_finish()
	pass


func _finish() -> void:
	if _done:
		return
	_done = true
	GameManager.finish_intro()
