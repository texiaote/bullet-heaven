extends Camera3D
## 锁定微俯视：街道横贯画面（世界 X），建筑在画面上方（+Z），路沿/废车在下方（-Z）

const ORTHO_SIZE := 16.5
const HEIGHT := 36.0
const SOUTH_OFFSET := 7.0

var _player: Node3D


func _ready() -> void:
	current = true
	projection = Camera3D.PROJECTION_ORTHOGONAL
	size = ORTHO_SIZE
	near = 0.05
	far = 220.0
	add_to_group("combat_camera")


func _physics_process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player) or not _player.is_inside_tree():
		_player = get_tree().get_first_node_in_group("player")
		return
	var focus := _player.global_position + Vector3(0, 0.45, 0)
	# 相机在玩家南侧上方，朝北俯视；屏幕上方 = 世界 +Z（建筑带）
	global_position = _player.global_position + Vector3(0, HEIGHT, -SOUTH_OFFSET)
	look_at(focus, Vector3(0, 0, 1))