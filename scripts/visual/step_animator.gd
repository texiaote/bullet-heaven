extends Node3D
## 四拍步态：腿前后摆 + 轻微侧身，避免滑步感

@export var step_speed: float = 9.5
@export var leg_swing: float = 0.38
@export var body_bob: float = 0.05
@export var irregular: float = 0.0

var _phase: float = 0.0
var _moving: bool = false
var _leg_l: Node3D
var _leg_r: Node3D
var _body: Node3D


func _ready() -> void:
	_leg_l = get_node_or_null("LegL")
	_leg_r = get_node_or_null("LegR")
	_body = get_node_or_null("BodyPivot")


func set_moving(on: bool, delta: float, speed_scale: float = 1.0) -> void:
	_moving = on
	if not on:
		_phase = lerp(_phase, 0.0, delta * 6.0)
		_apply_pose(0.0)
		return
	var spd := step_speed * speed_scale * (1.0 + randf_range(-irregular, irregular))
	_phase += delta * spd
	_apply_pose(_phase)


func _apply_pose(phase: float) -> void:
	var s := sin(phase)
	var c := cos(phase)
	if _leg_l:
		_leg_l.rotation.x = s * leg_swing
		_leg_l.position.z = s * 0.08
	if _leg_r:
		_leg_r.rotation.x = -s * leg_swing
		_leg_r.position.z = -s * 0.08
	if _body:
		_body.position.y = abs(c) * body_bob
		_body.rotation.z = s * 0.06