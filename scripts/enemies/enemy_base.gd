extends CharacterBody3D
class_name EnemyBase

const HIT_SPARK := preload("res://scripts/visual/hit_spark.gd")

var max_hp: float = 30.0
var hp: float = 30.0
var damage: float = 10.0
var speed: float = 2.8
var is_elite: bool = false
var _walk_phase: float = 0.0
var _flash: float = 0.0
var _stagger: float = 0.0
var _dying: bool = false
var _player: Node3D
var _physics_skip: bool = false

@onready var mesh: Node3D = $Visual


func setup(stats: Dictionary = {}) -> void:
	max_hp = stats.get("max_hp", max_hp)
	hp = max_hp
	damage = stats.get("damage", damage)
	speed = stats.get("speed", speed)
	is_elite = stats.get("elite", false)
	_dying = false
	_stagger = 0.0
	_flash = 0.0
	visible = true
	set_physics_process(true)
	_roll_outfit()
	_apply_elite_visual()


func _ready() -> void:
	add_to_group("enemy")
	collision_layer = 2
	collision_mask = 1 | 4


func _physics_process(delta: float) -> void:
	if _dying:
		return
	if GameManager.is_paused_levelup:
		return
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		return
	_physics_skip = global_position.distance_to(_player.global_position) > 42.0
	if _physics_skip and int(Time.get_ticks_msec() / 100) % 2 == 0:
		return
	_stagger = maxf(0.0, _stagger - delta)
	var to_p := _player.global_position - global_position
	to_p.y = 0
	var dist := to_p.length()
	if dist > 0.05:
		var dir := to_p / dist
		var spd := speed if _stagger <= 0 else speed * 0.15
		velocity = dir * spd
		move_and_slide()
		if mesh and mesh.has_method("set_moving"):
			mesh.call("set_moving", true, delta, speed / 2.8)
		elif mesh:
			_walk_phase += delta * (4.0 + randf() * 2.0)
			mesh.position.y = 0.85 + sin(_walk_phase) * 0.05
			mesh.rotation.y = atan2(dir.x, dir.z)
	elif mesh and mesh.has_method("set_moving"):
		mesh.call("set_moving", false, delta)
	if dist < 1.05 and _stagger <= 0:
		var pack: int = _nearby_zombie_count()
		var pack_mul := 1.0 + pack * 0.22
		if _player.has_method("take_damage"):
			_player.take_damage(damage * pack_mul * delta, global_position)
	_flash = maxf(0.0, _flash - delta * 4.0)
	_update_flash()


func _nearby_zombie_count() -> int:
	var n := 0
	for z in get_tree().get_nodes_in_group("enemy"):
		if z == self or not (z is Node3D):
			continue
		if z.global_position.distance_to(global_position) < 2.2:
			n += 1
	return n


func take_damage(amount: float, from_pos: Vector3, heavy: bool = false) -> void:
	if _dying:
		return
	hp -= amount
	_flash = 0.15
	Hitstop.freeze(0.08 if heavy else 0.035)
	_spawn_spark()
	if hp <= 0:
		die(from_pos)


func apply_stagger(t: float) -> void:
	_stagger = maxf(_stagger, t)


func die(from_pos: Vector3) -> void:
	if _dying:
		return
	_dying = true
	GameManager.add_kill(is_elite)
	Hitstop.freeze(0.12)
	AudioManager.play_sfx("kill")
	if is_elite:
		_spawn_pickup()
	_spawn_afterimage()
	get_tree().call_group("enemy_pool", "release", self)


func _spawn_spark() -> void:
	var s: Node3D = HIT_SPARK.new()
	get_tree().current_scene.add_child(s)
	s.global_position = global_position + Vector3(0, 1.0, 0)


func _spawn_pickup() -> void:
	var scene := preload("res://scenes/pickups/gear_pickup.tscn")
	var p := scene.instantiate()
	get_tree().current_scene.add_child(p)
	p.global_position = global_position + Vector3(0, 0.5, 0)


func _spawn_afterimage() -> void:
	var ghost := MeshInstance3D.new()
	ghost.mesh = BoxMesh.new()
	(ghost.mesh as BoxMesh).size = Vector3(0.5, 1.0, 0.35)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.4, 0.45, 0.42, 0.65)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost.material_override = gm
	ghost.global_position = global_position
	get_tree().current_scene.add_child(ghost)
	var tween := create_tween()
	tween.tween_property(ghost, "position:y", ghost.position.y + 0.8, 0.55)
	tween.parallel().tween_property(ghost, "scale", Vector3.ZERO, 0.55)
	tween.tween_callback(ghost.queue_free)


func _roll_outfit() -> void:
	if mesh == null or is_in_group("boss"):
		return
	var jackets: Array[Color] = [
		Color(0.45, 0.18, 0.16),
		Color(0.18, 0.28, 0.42),
		Color(0.28, 0.32, 0.22),
		Color(0.55, 0.52, 0.48),
		Color(0.22, 0.22, 0.24),
	]
	var jeans := Color(0.16, 0.2, 0.32)
	var col: Color = jackets[randi() % jackets.size()]
	for n in mesh.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name.contains("Eye"):
			continue
		var m := StandardMaterial3D.new()
		m.roughness = 0.78
		if mi.name.contains("Leg"):
			m.albedo_color = jeans
		elif mi.name == "Head" or mi.name.contains("Torso"):
			m.albedo_color = Color(0.38, 0.46, 0.34)
		else:
			m.albedo_color = col
		mi.material_override = m


func _apply_elite_visual() -> void:
	if not is_elite or mesh == null:
		return
	for c in mesh.get_children():
		_tint_meshes(c, Color(0.5, 0.28, 0.22))


func _tint_meshes(n: Node, col: Color) -> void:
	if n is MeshInstance3D and not n.name.contains("Eye"):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.75
		n.material_override = m
	for ch in n.get_children():
		_tint_meshes(ch, col)


func _update_flash() -> void:
	if mesh == null:
		return
	_set_flash_recursive(mesh)


func _set_flash_recursive(n: Node) -> void:
	if n is MeshInstance3D:
		var mat := n.get_active_material(0) as StandardMaterial3D
		if mat:
			if _flash > 0:
				mat.emission_energy_multiplier = 3.2
			elif n.name.contains("Eye"):
				mat.emission_energy_multiplier = 2.5
			else:
				mat.emission_energy_multiplier = 0.0
	for ch in n.get_children():
		_set_flash_recursive(ch)