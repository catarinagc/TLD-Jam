class_name OptionData
extends Resource

@export var value: int = 10
@export var texture: Texture2D
@export var text: String = ""
@export_range(1, 10) var sequence_length: int = 3

@export_group("Card art (optional)")
# Word cards: image drawn BEHIND the word. Leave empty to use the area's default.
@export var card_background: Texture2D
# Picture cards: small image drawn ON TOP of the picture, in a corner.
# Leave empty to use the area's default.
@export var overlay: Texture2D
