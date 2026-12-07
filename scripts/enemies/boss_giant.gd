extends EnemyBase

var _stomp_timer: float = 3.0


func _ready() -> void:
	super._ready()
	add_to_group("boss")


func setup(stats: Dictionary = {}) -> void:
	super.setup(stats)
	max_hp = 2500.0
	hp = max_hp
	speed = 1.2
	damage = 35.0
	scale = Vector3.ONE * 3.0
	_stomp_timer = 2.0


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _dying:
		return
	_stomp_timer -= delta
	if _stomp_timer <= 0:
		_stomp_timer = 2.5
		_do_stomp()


func _do_stomp() -> void:
	AudioManager.play_sfx("stomp")
	Hitstop.freeze(0.12)
	var area := $StompArea as Area3D
	if area == null:
		return
	for body in area.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(30.0, global_position)