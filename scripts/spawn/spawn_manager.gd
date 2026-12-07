extends Node3D

var _spawn_timer: float = 0.0
var _player: Node3D


func _ready() -> void:
	add_to_group("spawn_manager")
	_player = get_tree().get_first_node_in_group("player")


func _process(delta: float) -> void:
	if not GameManager.is_running or GameManager.is_paused_levelup:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		return
	_handle_bosses()
	var interval := _spawn_interval()
	_spawn_timer -= delta
	if _spawn_timer > 0:
		return
	_spawn_timer = interval
	var count := _spawn_batch()
	for i in count:
		_spawn_zombie()


func _spawn_interval() -> float:
	match GameManager.current_phase:
		GameManager.Phase.SETTLE:
			return 2.2
		GameManager.Phase.GROUPS:
			return 1.0
		GameManager.Phase.TIDES:
			return 0.55
		GameManager.Phase.SIEGE:
			return 0.35
		GameManager.Phase.RESCUE:
			return 0.28
	return 1.0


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
			return 8
	return 1


func _spawn_zombie() -> void:
	if _player == null:
		return
	var angle := randf() * TAU
	var dist := randf_range(14, 28)
	var offset := Vector3(cos(angle) * dist, 0, sin(angle) * dist)
	var pos := _player.global_position + offset
	var elite := false
	if GameManager.current_phase >= GameManager.Phase.GROUPS and randf() < 0.12:
		elite = true
	var stats := {"elite": elite}
	if GameManager.current_phase >= GameManager.Phase.TIDES:
		stats["speed"] = 3.2 + randf() * 0.8
		stats["max_hp"] = 40.0
	get_tree().call_group("enemy_pool", "spawn_at", pos, stats)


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