extends StaticBody3D

var flashlight

@export var item_data : ItemData

func _ready():
	var current_scene = get_tree().get_current_scene()
	var player = current_scene.get_node("player")
	flashlight = player.get_node("flashlight")

func inspect_item():
	get_tree().get_first_node_in_group("item_inspector").open(self)

func take_item():
	Inventory.add_item(item_data)
	flashlight.picked_up = true
	flashlight.flashlight_mesh.show()
	queue_free()
