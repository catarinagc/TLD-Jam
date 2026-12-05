extends Control

@export var animation_player: AnimationPlayer
@export var result_label: Label
@export var score_label: Label
@export var result_image: TextureRect

@export var show_scores := false

@export var fallback_duration := 4.0 
@export var skip_after := 1.0

var _done := false
var _age := 0.0


func _ready() -> void:
	var winner := GameManager.last_winner

	var text := "TIE!"
	var index := 2
	match winner:
		GameManager.Winner.EDITOR:
			text = "THE EDITOR WINS THE ROUND"
			index = 0
		GameManager.Winner.WRITER:
			text = "THE WRITER WINS THE ROUND"
			index = 1

	var round_data: RoundData = null
	if GameManager.current_round >= 0 and GameManager.current_round < GameManager.rounds.size():
		round_data = GameManager.rounds[GameManager.current_round]
		if round_data:
			var custom := round_data.get_final_title(index)
			if custom != "":
				text = custom
			var img := round_data.get_final_image(index)
			if result_image:
				result_image.texture = img
				result_image.visible = img != null

	result_label.text = text
	if score_label:
		score_label.visible = show_scores
		if show_scores:
			score_label.text = "Editor %d  -  %d Writer" % [GameManager.last_editor_score, GameManager.last_writer_score]

	await get_tree().create_timer(fallback_duration).timeout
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
	GameManager.continue_after_cutscene()
