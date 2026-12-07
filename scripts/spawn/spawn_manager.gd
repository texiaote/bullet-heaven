extends Node3D

var _spawn_timer: float = 0.0
var _player: Node3D
var _lull: float = 0.0


func _ready() -> void:
	add_to_group("spawn_manager")
	_player = get_tree().get_first_node_in_group("player")
	_spawn_timer = 1.0


func _process(delta: float) -> void:
	if not GameManager.is_running or GameManager.is_paused_levelup:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		return
	_handle_bosses()
	if _lull > 0.0:
		_lull -= delta
		return
	var interval := _spawn_interval()
	_spawn_timer -= delta
	if _spawn_timer > 0:
		return
	_spawn_timer = interval
	var count := _spawn_batch()
	for _i in count:
		var pool := get_tree().get_first_node_in_group("enemy_pool")
		if pool == null or not pool.can_spawn_zombie():
			break
		pool.spawn_at(_random_spawn_pos(), _zombie_stats())
	_maybe_start_lull()


func _random_spawn_pos() -> Vector3:
	var angle := randf() * TAU
	var dist := randf_range(14, 28)
	var offset := Vector3(cos(angle) * dist, 0, sin(angle) * dist)
	return _player.global_position + offset


func _zombie_stats() -> Dictionary:
	var elite := false
	if GameManager.current_phase >= GameManager.Phase.GROUPS and randf() < 0.14:
		elite = true
	var stats := {"elite": elite}
	match GameManager.current_phase:
		GameManager.Phase.SETTLE:
			stats["max_hp"] = 26.0
			stats["speed"] = 2.4
		GameManager.Phase.GROUPS:
			stats["max_hp"] = 32.0
			stats["speed"] = 2.9
		GameManager.Phase.TIDES:
			stats["speed"] = 3.2 + randf() * 0.7
			stats["max_hp"] = 42.0
		GameManager.Phase.SIEGE, GameManager.Phase.RESCUE:
			stats["speed"] = 3.5 + randf() * 0.9
			stats["max_hp"] = 48.0
	return stats


func _spawn_interval() -> float:
	var base: float
	match GameManager.current_phase:
		GameManager.Phase.SETTLE:
			base = 2.4
		GameManager.Phase.GROUPS:
			base = 1.05
		GameManager.Phase.TIDES:
			base = 0.62
		GameManager.Phase.SIEGE:
			base = 0.38
		GameManager.Phase.RESCUE:
			base = 0.3
		_:
			base = 1.0
	if GameManager.current_phase >= GameManager.Phase.TIDES:
		var wave := 0.55 + 0.45 * sin(GameManager.elapsed * 0.28)
		base /= clampf(wave, 0.4, 1.0)
	return base


func _spawn_batch() -> int:
	match GameManager.current_phase:
		GameManager.Phase.SETTLE:
			return 1
		GameManager.Phase.GROUPS:
			return 3
		GameManager.Phase.TIDES:
			return 5
		GameManager.Phase.SIEGE:
			return 7
		GameManager.Phase.RESCUE:
			return 9
	return 1


func _maybe_start_lull() -> void:
	if GameManager.current_phase == GameManager.Phase.TIDES:
		if randf() < 0.08:
			_lull = randf_range(1.2, 2.0)
	elif GameManager.current_phase == GameManager.Phase.SIEGE:
		if randf() < 0.04:
			_lull = randf_range(0.5, 1.0)


func _handle_bosses() -> void:
	if GameManager.elapsed >= 14.0 * 60.0 and not GameManager.boss_charge_spawned:
		GameManager.boss_charge_spawned = true
		_spawn_boss("charge")
	if GameManager.elapsed >= 22.0 * 60.0 and not GameManager.boss_giant_spawned:
		GameManager.boss_giant_spawned = true
		_spawn_boss("giant")


func _spawn_boss(kind: String) -> void:
	if _player == null:
		return
	var pos := _player.global_position + Vector3(12, 0, randf_range(-4, 4))
	get_tree().call_group("enemy_pool", "spawn_boss_at", pos, kind)