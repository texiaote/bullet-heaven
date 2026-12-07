extends Area3D

var _dir := Vector3.FORWARD
var _speed := 18.0
var _damage := 20.0
var _pierce_left := 8
var _hit_ids: Dictionary = {}


func launch(dir: Vector3, level: int) -> void:
	_dir = dir.normalized()
	_speed = 16.0 + level * 1.5
	_damage = 15.0 + level * 5.0
	_pierce_left = 5 + level * 2
	rotation.y = atan2(_dir.x, _dir.z)


func _physics_process(delta: float) -> void:
	position += _dir * _speed * delta
	if global_position.length() > 500:
		queue_free()


func _ready() -> void:
	body_entered.connect(_on_body)


func _on_body(body: Node3D) -> void:
	if not body.is_in_group("enemy"):
		return
	var id := body.get_instance_id()
	if _hit_ids.has(id):
		return
	_hit_ids[id] = true
	_pierce_left -= 1
	if body.has_method("take_damage"):
		body.take_damage(_damage, global_position)
	if _pierce_left <= 0:
		queue_free()