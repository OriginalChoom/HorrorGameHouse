extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var rich_text_label: RichTextLabel = $CanvasLayer/RichTextLabel
var endings: Array[String] = ["YOU ESCAPED", "YOU SURVIVED", "YOU MADE IT OUT", "YOU MANAGED TO SURVIVE", "THE END"]

func _ready() -> void:
	rich_text_label.text = endings.pick_random()
	animation_player.play("title_fade")
	await get_tree().create_timer(9.0, true).timeout
	get_tree().quit()
