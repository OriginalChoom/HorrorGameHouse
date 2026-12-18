extends Node

var is_frozen := false
var _can_pause_locked := false
var _previous_can_pause := true
var _previous_mouse_mode := Input.MOUSE_MODE_CAPTURED

func freeze() -> void:
	if is_frozen:
		return
	is_frozen = true
	_previous_mouse_mode = Input.mouse_mode
	if not _can_pause_locked:
		_previous_can_pause = GlobalInteractions.can_pause
		_can_pause_locked = true
	GlobalInteractions.can_pause = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

func unfreeze() -> void:
	if not is_frozen:
		return
	is_frozen = false
	Input.mouse_mode = _previous_mouse_mode
	get_tree().set_deferred("paused", false)
	await get_tree().create_timer(0.2).timeout
	if is_frozen:
		return  # frozen again during the delay, that close will restore it
	GlobalInteractions.can_pause = _previous_can_pause
	_can_pause_locked = false
