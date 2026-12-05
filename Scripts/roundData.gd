class_name RoundData
extends Resource

@export var title: String = "Round title"
@export var duration: float = 30.0
@export var picks: Array[PickData] = []

@export_group("Cutscene")
## Order: 0 = Editor wins, 1 = Writer wins, 2 = Tie
@export var finalTitles: Array[String] = ["", "", ""]
@export var finalImages: Array[Texture2D] = [null, null, null]


func get_final_title(winner: int) -> String:
	return finalTitles[winner] if winner < finalTitles.size() else ""


func get_final_image(winner: int) -> Texture2D:
	return finalImages[winner] if winner < finalImages.size() else null
