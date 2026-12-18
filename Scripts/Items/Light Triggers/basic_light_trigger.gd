extends Node3D

@export var light : Node3D

@onready var trigger_down: MeshInstance3D = $basic_light_switch/trigger_down
@onready var trigger_up: MeshInstance3D = $basic_light_switch/trigger_up

@onready var collision_up: CollisionShape3D = $StaticBody3D/collision_up
@onready var collision_down: CollisionShape3D = $StaticBody3D/collision_down

func turn_light():
	light.toggle_light()
	if trigger_up.visible:
		trigger_up.visible = false
		collision_up.visible = false
		collision_up.disabled = true
		trigger_down.visible = true
		collision_down.visible = true
		collision_down.disabled = false
	else:
		trigger_down.visible = false
		collision_down.visible = false
		collision_down.disabled = true
		trigger_up.visible = true
		collision_up.visible = true
		collision_up.disabled = false
