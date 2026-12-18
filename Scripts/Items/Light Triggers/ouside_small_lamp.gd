extends Node3D

@export var light: OmniLight3D
@export var bowl: MeshInstance3D
@export var emission_energy := 3.0

var mat: StandardMaterial3D

func _ready():
	light.visible = false
	mat = bowl.get_active_material(0).duplicate()
	bowl.set_surface_override_material(0, mat)
	mat.emission_enabled = true
	mat.emission_energy_multiplier = 0.0

func toggle_light():
	light.visible = !light.visible
	mat.emission_energy_multiplier = emission_energy if light.visible else 0.0
