extends Control
# Press A / Enter / Z to go back to the join screen.

const JOIN_SCENE := "res://Scenes/start_menu.tscn"

@export var result_label: Label
@export var details_label: Label

var _age := 0.0


func _ready() -> void:
	match GameManager.get_overall_winner():
		GameManager.Winner.EDITOR: result_label.text = "THE EDITOR WINS!"
		GameManager.Winner.WRITER: result_label.text = "THE WRITER WINS!"
		_: result_label.text = "IT'S A TIE!"

	details_label.text = "Rounds won:  Editor %d  -  %d Writer\nTotal points:  Editor %d  -  %d Writer\n\nPress A or Enter to play again" % [
		GameManager.wins_editor, GameManager.wins_writer,
		GameManager.total_editor, GameManager.total_writer,
	]


func _process(delta: float) -> void:
	_age += delta


func _input(event: InputEvent) -> void:
	if _age < 1.0:
		return
	var is_a = event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A
	var is_key = event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_Z]
	if is_a or is_key:
		get_tree().change_scene_to_file(JOIN_SCENE)
