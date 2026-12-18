extends CanvasLayer

@onready var note_view: NoteView = %note_view

var is_open := false
var froze_game := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func open(data: ItemData, as_image := false) -> void:
	if is_open or data == null:
		return
	if as_image:
		if not data.has_image():
			return
		note_view.show_image(data)
	else:
		if not data.is_readable():
			return
		note_view.show_text(data)
	is_open = true
	visible = true
	if not GameFreeze.is_frozen:
		GameFreeze.freeze()
		froze_game = true

func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	if froze_game:
		froze_game = false
		GameFreeze.unfreeze()

func _input(event):
	if not is_open:
		return
	if event.is_action_pressed("read") or event.is_action_pressed("examine") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
