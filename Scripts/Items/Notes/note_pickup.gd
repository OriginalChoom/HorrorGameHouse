extends StaticBody3D

@export var item_data : ItemData

func _ready():
	if item_data != null and item_data.inspect_scene != null:
		add_child(item_data.inspect_scene.instantiate())

func inspect_item():
	get_tree().get_first_node_in_group("item_inspector").open(self)

func take_item():
	Inventory.add_item(item_data)
	queue_free()
