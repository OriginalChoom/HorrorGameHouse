extends Node

signal changed

var items: Array[ItemData] = []
var used_ids := {}

func add_item(data: ItemData) -> void:
	if data == null or has_item(data.id) or not data.can_store_in_inventory:
		return
	items.append(data)
	changed.emit()
	
func has_item(id: String) -> bool:
	for data in items:
		if data.id == id:
			return true
	return false

func mark_used(id: String) -> void:
	if has_item(id):
		used_ids[id] = true
		changed.emit()
		
func is_used(id: String) -> bool:
	return used_ids.has(id)
	
func reset() -> void:
	items.clear()
	used_ids.clear()
	changed.emit()
