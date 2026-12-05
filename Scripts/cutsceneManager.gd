extends Control

@export var animation_player: AnimationPlayer
@export var result_label: Label
@export var score_label: Label

# Optional: nodes that are only visible for one outcome.
@export var editor_winner_nodes: Array[CanvasItem] = []
@export var writer_winner_nodes: Array[CanvasItem] = []
@export var tie_nodes: Array[CanvasItem] = []

## Debug only. Players should learn who won from the title, not from numbers.
@export var show_scores := false

@export var fallback_duration := 4.0 
@export var skip_after := 1.0   # seconds before the cutscene can be skipped

var _done := false
var _age := 0.0


func _ready() -> void:
	var winner := GameManager.last_winner

	var animation_name := "tie"
	var text := "TIE!"
	match winner:
		GameManager.Winner.EDITOR:
			animation_name = "editor_wins"
			text = "THE EDITOR WINS THE ROUND"
		GameManager.Winner.WRITER:
			animation_name = "writer_wins"
			text = "THE WRITER WINS THE ROUND"

	result_label.text = text
	if score_label:
		score_label.visible = show_scores
		if show_scores:
			score_label.text = "Editor %d  -  %d Writer" % [GameManager.last_editor_score, GameManager.last_writer_score]

	for n in editor_winner_nodes:
		n.visible = winner == GameManager.Winner.EDITOR
	for n in writer_winner_nodes:
		n.visible = winner == GameManager.Winner.WRITER
	for n in tie_nodes:
		n.visible = winner == GameManager.Winner.TIE

	if animation_player and animation_player.has_animation(animation_name):
		animation_player.animation_finished.connect(func(_name): _finish())
		animation_player.play(animation_name)
	else:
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
