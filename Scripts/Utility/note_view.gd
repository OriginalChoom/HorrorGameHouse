class_name NoteView
extends Control

@onready var image: TextureRect = %image
@onready var text_label: RichTextLabel = %text_label

func show_text(data: ItemData) -> void:
	image.visible = false
	text_label.visible = true
	text_label.text = data.note_text
	text_label.scroll_to_line(0)

func show_image(data: ItemData) -> void:
	text_label.visible = false
	image.visible = true
	image.texture = data.note_page
