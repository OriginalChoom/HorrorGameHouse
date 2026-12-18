extends Node3D

@export var fade_in_time := 0.6
@export var fade_out_time := 0.4
@export var float_amplitude := 0.03   # gentle bobbing, set to 0 to disable
@export var float_speed := 1.5

@onready var label: Label3D = $Label3D
@onready var trigger: Area3D = $ProximityTrigger

var _tween: Tween
var _base_y: float
var _time := 0.0

func _ready() -> void:
	_base_y = label.position.y
	_set_alpha(0.0)
	trigger.body_entered.connect(_on_body_entered)
	trigger.body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if float_amplitude > 0.0 and label.modulate.a > 0.0:
		_time += delta
		label.position.y = _base_y + sin(_time * float_speed) * float_amplitude

func _on_body_entered(body: Node3D) -> void:
	if body.name == "player":
		_fade_to(1.0, fade_in_time)

func _on_body_exited(body: Node3D) -> void:
	if body.name == "player":
		_fade_to(0.0, fade_out_time)

func _fade_to(target: float, duration: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(label, "modulate:a", target, duration)
	_tween.tween_property(label, "outline_modulate:a", target, duration)

func _set_alpha(a: float) -> void:
	label.modulate.a = a
	label.outline_modulate.a = a
