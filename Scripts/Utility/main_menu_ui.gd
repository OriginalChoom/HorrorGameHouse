extends Control

@onready var start: Button = $Start
@onready var settings: Button = $Settings
@onready var controls: Button = $Controls
@onready var quit: Button = $Quit

func _ready() -> void:
	start.pressed.connect(game_start)
	settings.pressed.connect(game_settings)
	controls.pressed.connect(game_controls)
	quit.pressed.connect(game_quit)

func game_start():
	get_tree().change_scene_to_file("res://Scenes/Levels/level01_test.tscn")

func game_settings():
	pass
	
func game_controls():
	pass
	
func game_quit():
	get_tree().quit()
