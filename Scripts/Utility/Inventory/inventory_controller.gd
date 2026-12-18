extends CanvasLayer

const SLOT_SIZE := Vector2(110, 110)

@onready var grid: GridContainer = $MarginContainer/HBoxContainer/VBoxContainer/ScrollContainer/grid
@onready var viewer: ItemViewer = %item_viewer
@onready var note_view: NoteView = %note_view
@onready var name_label: Label = %name_label
@onready var desc_label: Label = %desc_label
@onready var used_label: Label = %used_label
@onready var hint_label: Label = %hint_label

var is_open := false
var is_reading := false
var selected: ItemData
var button_group := ButtonGroup.new()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _input(event):
	if NoteReader.is_open:
		return
	if is_open:
		if event.is_action_pressed("ui_cancel"):
			if is_reading:
				_set_reading(false)
			else:
				_close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("inventory"):
			_close()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("read") and selected != null and selected.is_readable():
			_set_reading(not is_reading)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("examine") and selected != null and selected.has_image():
			NoteReader.open(selected, true)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("inventory") and GlobalInteractions.can_pause and not get_tree().paused:
		_open()
		get_viewport().set_input_as_handled()

func _open():
	_refresh()
	_clear_details()
	is_open = true
	visible = true
	GameFreeze.freeze()

func _close():
	if not is_open:
		return
	is_open = false
	visible = false
	viewer.clear()
	GameFreeze.unfreeze()

func _set_reading(value: bool) -> void:
	is_reading = value
	viewer.dragging = false
	viewer.visible = not value
	note_view.visible = value
	if value:
		note_view.show_text(selected)
	_update_hint()

func _update_hint() -> void:
	var parts := PackedStringArray()
	if selected != null:
		if selected.is_readable():
			parts.append("[R] - Back" if is_reading else "[R] - Read")
		if selected.has_image():
			parts.append("[Q] - Examine")
	hint_label.text = "     ".join(parts)

func _refresh():
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	for data in Inventory.items:
		var slot := Button.new()
		slot.custom_minimum_size = SLOT_SIZE
		slot.focus_mode = Control.FOCUS_NONE
		slot.toggle_mode = true
		slot.button_group = button_group
		slot.expand_icon = true
		if data.icon != null:
			slot.icon = data.icon
		else:
			slot.text = data.item_name
		if Inventory.is_used(data.id):
			slot.modulate = Color(1, 1, 1, 0.5)
		slot.pressed.connect(_select.bind(data))
		grid.add_child(slot)

func _select(data: ItemData):
	_set_reading(false)
	selected = data
	viewer.show_model(data.inspect_scene)
	name_label.text = data.item_name
	desc_label.text = data.description
	used_label.text = data.used_text if Inventory.is_used(data.id) else ""
	_update_hint()

func _clear_details():
	_set_reading(false)
	selected = null
	viewer.clear()
	name_label.text = ""
	desc_label.text = ""
	used_label.text = ""
	_update_hint()
