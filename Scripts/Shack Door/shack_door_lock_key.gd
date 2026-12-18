extends RigidBody3D

@export var shack_door_key_position : Array[Node3D]
@onready var random = RandomNumberGenerator.new()

@export var item_data: ItemData

func _ready() -> void:
	var random_position = random.randi_range(0, shack_door_key_position.size() - 1)
	global_transform.origin = shack_door_key_position[random_position].global_transform.origin

func inspect_item():
	get_tree().get_first_node_in_group("item_inspector").open(self)

func take_item():
	var shack_door = get_node("/root/" + get_tree().current_scene.name + "/shack_door")
	shack_door.shack_key_picked_up()
	Inventory.add_item(item_data)
	queue_free()
