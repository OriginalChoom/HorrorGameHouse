extends CanvasLayer

@onready var viewer: ItemViewer = $item_viewer
@onready var name_label: Label = $name_label
@onready var desc_label: Label = $desc_label
@onready var hint_label: Label = %hint_label

var is_inspecting := false
var current_item: Node

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("item_inspector")
	visible = false

func open(item: Node):
	if is_inspecting:
		return
	current_item = item
	var data: ItemData = item.item_data
	viewer.show_model(data.inspect_scene)
	name_label.text = data.item_name
	desc_label.text = data.description
	hint_label.text = _build_hint(data)
	is_inspecting = true
	visible = true
	GameFreeze.freeze()

func _build_hint(data: ItemData) -> String:
	var parts := PackedStringArray()
	if data.is_readable():
		parts.append("[R] - Read")
	if data.has_image():
		parts.append("[Q] - Examine")
	if data.can_store_in_inventory:
		parts.append("[E] - Take")
	parts.append("[Esc] - Leave")
	return "     ".join(parts)

func _input(event):
	if not is_inspecting or NoteReader.is_open:
		return
	if not is_instance_valid(current_item):
		_close()
		get_viewport().set_input_as_handled()
		return
	var data: ItemData = current_item.item_data
	if event.is_action_pressed("interact"):
		if data.can_store_in_inventory:
			var item := current_item
			_close()
			item.take_item()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("read") and data.is_readable():
		NoteReader.open(data)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("examine") and data.has_image():
		NoteReader.open(data, true)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()

func _close():
	if not is_inspecting:
		return
	viewer.clear()
	current_item = null
	is_inspecting = false
	visible = false
	GameFreeze.unfreeze()
