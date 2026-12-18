extends RigidBody3D

@export var item_data: ItemData

func inspect_item():
	get_tree().get_first_node_in_group("item_inspector").open(self)

func take_item():
	Inventory.add_item(item_data)
	GlobalInteractions.has_crowbar = true
	queue_free()
