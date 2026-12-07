extends Node

var _accum: float = 0.0


func freeze(duration: float) -> void:
	_accum = maxf(_accum, duration)


func _process(delta: float) -> void:
	if _accum > 0.0:
		_accum -= delta
		if Engine.time_scale > 0.1:
			Engine.time_scale = 0.05
	else:
		Engine.time_scale = GameManager.time_scale_debug