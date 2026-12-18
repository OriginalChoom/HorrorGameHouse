class_name ItemViewer
extends Control

@export var rotate_speed := 0.01
@export var target_size := 0.4
@export var start_distance := 0.7
@export var min_distance := 0.4
@export var max_distance := 1.3
@export var zoom_step := 0.08
@export var zoom_smoothness := 10.0

@onready var camera: Camera3D = $SubViewportContainer/SubViewport/Camera3D
@onready var pivot: Node3D = $SubViewportContainer/SubViewport/pivot

var holder: Node3D
var zoom_target := 0.7
var dragging := false

func show_model(scene: PackedScene) -> void:
	clear()
	if scene == null:
		return
	pivot.transform = Transform3D.IDENTITY
	camera.position.z = start_distance
	zoom_target = start_distance
	holder = Node3D.new()
	pivot.add_child(holder)
	holder.add_child(scene.instantiate())
	_fit_model()

func clear() -> void:
	dragging = false
	if is_instance_valid(holder):
		pivot.remove_child(holder)
		holder.queue_free()
	holder = null

func _fit_model() -> void:
	var aabb := _get_combined_aabb(holder)
	if aabb.size == Vector3.ZERO:
		return
	var s := target_size / aabb.size.length()
	holder.scale = Vector3.ONE * s
	holder.position = -aabb.get_center() * s

func _get_combined_aabb(root: Node3D) -> AABB:
	var combined := AABB()
	var first := true
	for node in root.find_children("*", "VisualInstance3D", true, false):
		var visual := node as VisualInstance3D
		var box: AABB = visual.global_transform * visual.get_aabb()
		if first:
			combined = box
			first = false
		else:
			combined = combined.merge(box)
	return combined

func _process(delta: float) -> void:
	var weight := 1.0 - exp(-zoom_smoothness * delta)
	camera.position.z = lerpf(camera.position.z, zoom_target, weight)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if dragging:
			pivot.rotate(Vector3.UP, event.relative.x * rotate_speed)
			pivot.rotate(Vector3.RIGHT, event.relative.y * rotate_speed)
			pivot.transform = pivot.transform.orthonormalized()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
		elif event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom_target = clampf(zoom_target - zoom_step, min_distance, max_distance)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom_target = clampf(zoom_target + zoom_step, min_distance, max_distance)
