extends Node3D

const STRIKE_SCENE := preload("res://scenes/weapons/zhui_huo_strike.tscn")

var _player: Node3D
var _level: int = 1
var _timer: float = 0.0


func setup(player: Node3D, level: int) -> void:
	_player = player
	_level = level
	_timer = 0.5


func _process(delta: float) -> void:
	if _player == null or GameManager.is_paused_levelup:
		return
	_timer -= delta
	if _timer > 0:
		return
	_timer = maxf(1.8 - _level * 0.12, 0.7)
	var offset := Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
	var pos := _player.global_position + offset
	pos = _snap_to_ground(pos)
	var strike := STRIKE_SCENE.instantiate()
	get_tree().current_scene.add_child(strike)
	strike.global_position = pos
	if strike.has_method("setup"):
		strike.setup(_level)


func _snap_to_ground(pos: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var from := pos + Vector3(0, 30, 0)
	var to := pos + Vector3(0, -30, 0)
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 4
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return pos
	if hit.collider and hit.collider.is_in_group("car_roof"):
		var q2 := PhysicsRayQueryParameters3D.create(from, to)
		q2.collision_mask = 4
		q2.exclude = [hit.collider.get_rid()]
		var hit2 := space.intersect_ray(q2)
		if not hit2.is_empty():
			return hit2.position
	return hit.position