extends Camera3D

var _shake: float = 0.0
var _base_pos := Vector3.ZERO


func _ready() -> void:
	_base_pos = position
	add_to_group("player_camera")


func add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.5)
		position = _base_pos + Vector3(
			randf_range(-1, 1) * _shake * 0.12,
			randf_range(-1, 1) * _shake * 0.08,
			0,
		)
	else:
		position = position.lerp(_base_pos, delta * 12.0)