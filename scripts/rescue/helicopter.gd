extends Node3D

var _player: Node3D
var _landed: bool = false
var _active: bool = false
var _blink: float = 0.0


func _ready() -> void:
	visible = false
	GameManager.phase_changed.connect(_on_phase)


func _on_phase(p: int) -> void:
	if p == GameManager.Phase.RESCUE:
		_activate()


func _activate() -> void:
	_active = true
	visible = true
	_player = get_tree().get_first_node_in_group("player")
	AudioManager.play_sfx("heli")


func _process(delta: float) -> void:
	if not _active or _landed:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		return
	_blink += delta
	var target := _player.global_position + Vector3(-10, 14, -2)
	global_position = global_position.lerp(target, delta * 0.75)
	global_position.y = maxf(global_position.y, 10.0)
	if global_position.distance_to(_player.global_position) < 6.5:
		_land()
	rotation.y += delta * 1.6
	if has_node("Beacon"):
		var b: OmniLight3D = $Beacon
		b.light_energy = 1.1 + sin(_blink * 8.0) * 0.5


func _land() -> void:
	_landed = true
	global_position = _player.global_position + Vector3(0, 0.1, 2)
	GameManager.end_run(true)
	get_tree().call_group("game_over_ui", "show_result", true)