extends Node3D

const WAVE_SCENE := preload("res://scenes/weapons/ci_lang_wave.tscn")

var _player: CharacterBody3D
var _level: int = 1
var _timer: float = 0.0
var _last_move_dir := Vector3(1, 0, 0)


func setup(player: Node3D, level: int) -> void:
	_player = player as CharacterBody3D
	_level = level
	_timer = 0.3


func _process(delta: float) -> void:
	if _player == null or GameManager.is_paused_levelup:
		return
	if _player.velocity.length_squared() > 0.01:
		var v := _player.velocity
		_last_move_dir = Vector3(v.x, 0, v.z).normalized()
	_timer -= delta
	if _timer > 0:
		return
	_timer = maxf(0.9 - _level * 0.05, 0.35)
	var count := 1 + (_level - 1) / 3
	for i in count:
		var wave := WAVE_SCENE.instantiate()
		get_tree().current_scene.add_child(wave)
		wave.global_position = _player.global_position + Vector3(0, 0.4, 0)
		if wave.has_method("launch"):
			var spread := deg_to_rad(12.0 * i - 6.0 * (count - 1))
			var dir := _last_move_dir.rotated(Vector3.UP, spread)
			wave.launch(dir, _level)