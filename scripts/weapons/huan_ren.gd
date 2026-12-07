extends Node3D

const BLADE_SCENE := preload("res://scenes/weapons/huan_ren_blade.tscn")

var _player: Node3D
var _level: int = 1
var _blades: Array[Node3D] = []
var _angle: float = 0.0


func setup(player: Node3D, level: int) -> void:
	_player = player
	_level = level
	for c in _blades:
		c.queue_free()
	_blades.clear()
	var count := 1 + (_level - 1) / 2
	var radius := 1.2 + _level * 0.15
	for i in count:
		var b := BLADE_SCENE.instantiate() as Node3D
		add_child(b)
		b.set_meta("orbit_index", i)
		b.set_meta("orbit_count", count)
		b.set_meta("orbit_radius", radius)
		_blades.append(b)
		if b.has_method("configure"):
			b.call("configure", 14.0 + _level * 7.0)


func _process(delta: float) -> void:
	if _player == null:
		return
	global_position = _player.global_position
	_angle += delta * (2.5 + _level * 0.3)
	for b in _blades:
		var i: int = b.get_meta("orbit_index")
		var count: int = b.get_meta("orbit_count")
		var radius: float = b.get_meta("orbit_radius")
		var a := _angle + TAU * float(i) / float(count)
		b.position = Vector3(cos(a) * radius, 0.55, sin(a) * radius)
		b.rotation.y = a