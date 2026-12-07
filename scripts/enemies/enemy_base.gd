extends CharacterBody3D
class_name EnemyBase

var max_hp: float = 30.0
var hp: float = 30.0
var damage: float = 8.0
var speed: float = 2.8
var is_elite: bool = false
var _walk_phase: float = 0.0
var _flash: float = 0.0
var _stagger: float = 0.0
var _dying: bool = false
var _player: Node3D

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
	_stagger = maxf(0.0, _stagger - delta)
	var to_p := _player.global_position - global_position
	to_p.y = 0
	var dist := to_p.length()
	if dist > 0.05:
		var dir := to_p / dist
		var spd := speed if _stagger <= 0 else speed * 0.2
		velocity = dir * spd
		move_and_slide()
		_walk_phase += delta * (4.0 + randf() * 2.0)
		if mesh:
			mesh.position.y = 0.85 + sin(_walk_phase) * 0.05
			mesh.rotation.y = atan2(dir.x, dir.z)
	if dist < 1.1 and _stagger <= 0:
		if _player.has_method("take_damage"):
			_player.take_damage(damage * delta, global_position)
	_flash = maxf(0.0, _flash - delta * 4.0)
	_update_flash()


func take_damage(amount: float, from_pos: Vector3, heavy: bool = false) -> void:
	if _dying:
		return
	hp -= amount
	_flash = 0.15
	Hitstop.freeze(0.08 if heavy else 0.03)
	if hp <= 0:
		die(from_pos)


func apply_stagger(t: float) -> void:
	_stagger = maxf(_stagger, t)


func die(from_pos: Vector3) -> void:
	if _dying:
		return
	_dying = true
	GameManager.add_kill(is_elite)
	Hitstop.freeze(0.1)
	AudioManager.play_sfx("kill")
	if is_elite:
		_spawn_pickup()
	_spawn_afterimage()
	get_tree().call_group("enemy_pool", "release", self)


func _spawn_pickup() -> void:
	var scene := preload("res://scenes/pickups/gear_pickup.tscn")
	var p := scene.instantiate()
	get_tree().current_scene.add_child(p)
	p.global_position = global_position + Vector3(0, 0.5, 0)


func _spawn_afterimage() -> void:
	var ghost := MeshInstance3D.new()
	ghost.mesh = BoxMesh.new()
	(ghost.mesh as BoxMesh).size = Vector3(0.5, 1.0, 0.35)
	ghost.global_position = global_position
	get_tree().current_scene.add_child(ghost)
	var tween := create_tween()
	tween.tween_property(ghost, "position:y", ghost.position.y + 0.8, 0.5)
	tween.parallel().tween_property(ghost, "scale", Vector3.ZERO, 0.5)
	tween.tween_callback(ghost.queue_free)


func _apply_elite_visual() -> void:
	if not is_elite or mesh == null:
		return
	for c in mesh.get_children():
		if c is MeshInstance3D:
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(0.55, 0.38, 0.32)
			c.material_override = m


func _update_flash() -> void:
	if mesh == null:
		return
	for c in mesh.get_children():
		if c is MeshInstance3D:
			var mat := c.get_active_material(0) as StandardMaterial3D
			if mat:
				mat.emission_energy_multiplier = 3.0 if _flash > 0 else 0.0