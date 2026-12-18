extends RigidBody3D

@export var garden_door_key_positions : Array[Node3D]
@onready var random = RandomNumberGenerator.new()

@export var item_data : ItemData

func _ready() -> void:
	var random_position = random.randi_range(0, garden_door_key_positions.size() - 1)
	global_transform.origin = garden_door_key_positions[random_position].global_transform.origin

func inspect_item():
	get_tree().get_first_node_in_group("item_inspector").open(self)

func take_item():
	var garden_door = get_node("/root/" + get_tree().current_scene.name + "/garden_door")
	garden_door.key_picked_up()
	Inventory.add_item(item_data)
	queue_free()
