extends Node3D

var _level: int = 1
var _phase: float = 0.0
var _radius: float = 2.5


func setup(level: int) -> void:
	_level = level
	_radius = 2.0 + level * 0.5
	var mesh := $Indicator as MeshInstance3D
	if mesh:
		mesh.scale = Vector3(_radius, 1, _radius)


func _process(delta: float) -> void:
	_phase += delta
	if _phase < 0.35:
		return
	if _phase < 0.4:
		_apply_damage()
	if _phase > 1.2:
		queue_free()


func _apply_damage() -> void:
	var area := $DamageArea as Area3D
	if area == null:
		return
	for body in area.get_overlapping_bodies():
		if body.is_in_group("enemy") and body.has_method("take_damage"):
			body.take_damage(25.0 + _level * 8.0, global_position, true)
		if body.is_in_group("enemy") and body.has_method("apply_stagger"):
			body.apply_stagger(0.55)
	Hitstop.freeze(0.05)
	AudioManager.play_sfx("zhui_huo")