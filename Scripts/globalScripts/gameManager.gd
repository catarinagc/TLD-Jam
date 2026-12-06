extends Node
## Editor = picks images, plays on a controller.
## Writer = picks words, plays on the keyboard.

enum Winner { EDITOR, WRITER, TIE }

signal round_recorded(round_index: int, winner: Winner)
signal game_finished(winner: Winner)

const GAME_SCENE := "res://scenes/game.tscn"
const CUTSCENE_SCENE := "res://scenes/cutscene.tscn"
const RESULTS_SCENE := "res://scenes/results.tscn"

const ROUND_PATHS: Array[String] = [
	"res://data/rounds/round_01.tres",
	"res://data/rounds/round_02.tres",
	#"res://data/rounds/round_03.tres",
]

const DAY_INTROS: Array[String] = [
	"res://Scenes/Day1_scene.tscn",
	"res://Scenes/Day2_scene.tscn",
	"res://Scenes/Day3_scene.tscn",	
]

var rounds: Array[RoundData] = []
var current_round := -1

# The editor's controller (joypad device id, -1 until assigned).
var editor_device := -1

var total_editor := 0
var total_writer := 0
var wins_editor := 0
var wins_writer := 0
var history: Array[Dictionary] = [] 

# Result of the round that just ended. The cutscene scene reads these.
var last_winner := Winner.TIE
var last_editor_score := 0
var last_writer_score := 0


func _ready() -> void:
	_load_rounds()


func _load_rounds() -> void:
	rounds.clear()
	for path in ROUND_PATHS:
		var data := load(path) as RoundData
		if data:
			rounds.append(data)
		else:
			push_error("GameManager: could not load round at %s" % path)

func assign_editor_controller(device: int) -> void:
	editor_device = device

func devices_ready() -> bool:
	return editor_device >= 0


func start_game() -> void:
	if not devices_ready():
		push_error("GameManager: assign the editor's controller before start_game()")
		return
	_reset_scores()
	current_round = -1
	_go_to_round()

func _go_to_round() -> void:
	var next := current_round + 1
	if next < DAY_INTROS.size() and ResourceLoader.exists(DAY_INTROS[next]):
		get_tree().change_scene_to_file(DAY_INTROS[next])
	else:
		get_tree().change_scene_to_file(GAME_SCENE)

## Called by the intro scene when it ends.
func finish_intro() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)   # RoundManager calls next_round() here
	
func _reset_scores() -> void:
	total_editor = 0
	total_writer = 0
	wins_editor = 0
	wins_writer = 0
	history.clear()

func has_next_round() -> bool:
	return current_round + 1 < rounds.size()


func next_round() -> RoundData:
	current_round += 1
	return rounds[current_round]

func finish_round(editor_score: int, writer_score: int) -> void:
	last_editor_score = editor_score
	last_writer_score = writer_score
	last_winner = record_round(editor_score, writer_score)
	get_tree().change_scene_to_file(CUTSCENE_SCENE)


func continue_after_cutscene() -> void:
	if has_next_round():
		_go_to_round()
	else:
		finish_game()


## Stores a round result and returns the winner.
func record_round(editor_score: int, writer_score: int) -> Winner:
	var winner := Winner.TIE
	if editor_score > writer_score:
		winner = Winner.EDITOR
		wins_editor += 1
	elif writer_score > editor_score:
		winner = Winner.WRITER
		wins_writer += 1

	total_editor += editor_score
	total_writer += writer_score
	history.append({"editor": editor_score, "writer": writer_score, "winner": winner})
	round_recorded.emit(current_round, winner)
	return winner

func get_overall_winner() -> Winner:
	if wins_editor != wins_writer:
		return Winner.EDITOR if wins_editor > wins_writer else Winner.WRITER
	if total_editor != total_writer:
		return Winner.EDITOR if total_editor > total_writer else Winner.WRITER
	return Winner.TIE


func finish_game() -> void:
	game_finished.emit(get_overall_winner())
	get_tree().change_scene_to_file(RESULTS_SCENE)
