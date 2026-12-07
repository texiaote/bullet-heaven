extends Area3D

var _damage: float = 12.0
var _cooldown: Dictionary = {}


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body)


func _on_body(body: Node3D) -> void:
	if not body.is_in_group("enemy"):
		return
	var id := body.get_instance_id()
	if _cooldown.has(id) and _cooldown[id] > 0:
		return
	_cooldown[id] = 0.25
	if body.has_method("take_damage"):
		body.take_damage(_damage, global_position)