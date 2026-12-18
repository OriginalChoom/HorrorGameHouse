extends Node3D

@export var light : Node3D

func turn_light_automatic(body):
	if body.name == "player":
		light.toggle_light()

func turn_off_light_automatic(body):
	if body.name == "player":
		await get_tree().create_timer(3.0).timeout
		light.toggle_light()
