extends Area3D

@onready var fade: Control = $CanvasLayer/fade
@onready var canvas_layer: CanvasLayer = $CanvasLayer

func enter_trigger(body):
	if body.name == "player":
		GlobalInteractions.can_pause = false
		canvas_layer.visible = true
		fade_to_black()
		await get_tree().create_timer(6.0, true).timeout
		get_tree().call_deferred("change_scene_to_file", "res://Scenes/Levels/ending_scene.tscn")

func fade_to_black(duration: float = 5.0) -> void:
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, duration)
