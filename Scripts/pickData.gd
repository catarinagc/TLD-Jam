class_name PickData
extends Resource

@export_group("Editor")
@export var editor_options: Array[OptionData] = []  

@export_group("Writer")
@export var writer_options: Array[OptionData] = []  
@export var page_texture: Texture2D                 

@export var blank_position := Vector2(0.5, 0.5)
@export_multiline var text_before := ""
@export_multiline var text_after := ""
