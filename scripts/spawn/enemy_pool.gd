extends Node

const ZOMBIE_SCENE := preload("res://scenes/enemies/zombie.tscn")
const BOSS_CHARGE := preload("res://scenes/enemies/boss_charge.tscn")
const BOSS_GIANT := preload("res://scenes/enemies/boss_giant.tscn")

var _pool: Array[EnemyBase] = []
var _active: Array[EnemyBase] = []
const POOL_SIZE := 120


func _ready() -> void:
	add_to_group("enemy_pool")
	for i in POOL_SIZE:
		var z := ZOMBIE_SCENE.instantiate() as EnemyBase
		add_child(z)
		z.visible = false
		z.set_physics_process(false)
		_pool.append(z)


func active_zombie_count() -> int:
	var n := 0
	for e in _active:
		if is_instance_valid(e) and not e.is_in_group("boss"):
			n += 1
	return n


func can_spawn_zombie() -> bool:
	return active_zombie_count() < GameManager.zombie_soft_cap()


func spawn_at(pos: Vector3, stats: Dictionary = {}) -> bool:
	if not can_spawn_zombie():
		return false
	var e := _acquire()
	if e == null:
		return false
	e.global_position = pos
	e.setup(stats)
	_active.append(e)
	return true


func spawn_boss_at(pos: Vector3, kind: String) -> void:
	var scene := BOSS_CHARGE if kind == "charge" else BOSS_GIANT
	var b := scene.instantiate() as EnemyBase
	add_child(b)
	b.global_position = pos
	b.setup({})
	_active.append(b)


func release(enemy: EnemyBase) -> void:
	enemy.visible = false
	enemy.set_physics_process(false)
	_active.erase(enemy)
	if enemy.is_in_group("boss"):
		enemy.queue_free()
		return
	if _pool.size() < POOL_SIZE:
		_pool.append(enemy)
	else:
		enemy.queue_free()


func _acquire() -> EnemyBase:
	while _pool.size() > 0:
		var e: EnemyBase = _pool.pop_back() as EnemyBase
		if is_instance_valid(e):
			e.visible = true
			e.set_physics_process(true)
			return e
	var z := ZOMBIE_SCENE.instantiate() as EnemyBase
	add_child(z)
	return z