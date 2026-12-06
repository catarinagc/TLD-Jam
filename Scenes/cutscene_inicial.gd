extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var animation_name := "cutscene_inicial"

func _ready() -> void:
	if animation_player and animation_player.has_animation(animation_name):
		animation_player.play(animation_name)
		await animation_player.animation_finished
	_finish()

func _finish() -> void:
	GameManager.start_game()
