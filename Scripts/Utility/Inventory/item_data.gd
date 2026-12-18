class_name ItemData
extends Resource

@export var id := ""  # unique, e.g. "mansion_key"
@export var item_name := ""
@export_multiline var description := ""
@export var icon: Texture2D
@export var inspect_scene: PackedScene
@export var used_text := "This item has been used."
@export var can_store_in_inventory := true

@export_group("Readable")
@export_multiline var note_text := ""  # supports BBCode, e.g. [b]bold[/b]
@export var note_page: Texture2D       # optional custom paper for this note

func is_readable() -> bool:
	return note_text != ""

func has_image() -> bool:
	return note_page != null
