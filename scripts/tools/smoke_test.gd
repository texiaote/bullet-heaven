extends SceneTree

const RUN_SEC := 8.0
var _t := 0.0


func _initialize() -> void:
	var err := change_scene_to_file("res://scenes/main.tscn")
	if err != OK:
		push_error("Failed to load main: %s" % err)
		quit(1)


func _process(delta: float) -> bool:
	_t += delta
	GameManager.time_scale_debug = 4.0
	if _t > 2.0 and _t < 2.05:
		GameManager.debug_set_time(14.0 * 60.0)
	if _t > RUN_SEC:
		print("SMOKE_OK elapsed=", _t, " kills=", GameManager.kills, " phase=", GameManager.current_phase)
		quit(0)
	return true