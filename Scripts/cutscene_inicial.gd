extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var animation_name := "cutscene_inicial"
@export var skip_after := 2.0

var _age := 0.0

func _ready() -> void:
	if animation_player and animation_player.has_animation(animation_name):
		animation_player.play(animation_name)
		await animation_player.animation_finished
	_finish()

func _finish() -> void:
	GameManager.showHowToPlay()
	#GameManager.start_game()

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
