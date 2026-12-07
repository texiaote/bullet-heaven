extends EnemyBase

enum State { IDLE, TELEGRAPH, CHARGE }

var _state: State = State.IDLE
var _charge_dir := Vector3.RIGHT
var _timer: float = 0.0
var _arrow: MeshInstance3D
var _warn_mat: StandardMaterial3D


func _ready() -> void:
	super._ready()
	add_to_group("boss")


func setup(stats: Dictionary = {}) -> void:
	super.setup(stats)
	max_hp = 800.0
	hp = max_hp
	speed = 1.5
	damage = 25.0
	scale = Vector3.ONE * 1.8
	_state = State.IDLE
	_timer = 2.0
	_ensure_arrow()


func _ensure_arrow() -> void:
	if _arrow:
		return
	_arrow = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(9.0, 0.05, 0.42)
	_arrow.mesh = mesh
	_warn_mat = StandardMaterial3D.new()
	_warn_mat.albedo_color = Color(1, 0.85, 0.1)
	_warn_mat.emission_enabled = true
	_warn_mat.emission = Color(1, 0.75, 0.05)
	_warn_mat.emission_energy_multiplier = 4.0
	_arrow.material_override = _warn_mat
	add_child(_arrow)
	_arrow.position = Vector3(0, 0.08, 0)
	var head := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.55, 0.05, 1.15)
	head.mesh = hm
	head.material_override = _warn_mat
	head.position = Vector3(4.7, 0, 0)
	_arrow.add_child(head)


func _physics_process(delta: float) -> void:
	if _dying:
		return
	_timer -= delta
	_arrow.visible = _state == State.TELEGRAPH
	if _state == State.TELEGRAPH and _warn_mat:
		_warn_mat.emission_energy_multiplier = 2.0 + sin(Time.get_ticks_msec() * 0.02) * 0.8
	match _state:
		State.IDLE:
			velocity = Vector3.ZERO
			move_and_slide()
			super._physics_process(delta)
			if _timer <= 0:
				_start_telegraph()
		State.TELEGRAPH:
			velocity = Vector3.ZERO
			if _timer <= 0:
				_start_charge()
		State.CHARGE:
			velocity = _charge_dir * 13.0
			move_and_slide()
			_check_charge_hits()
			if _timer <= 0:
				_state = State.IDLE
				_timer = 2.5


func _check_charge_hits() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var body := col.get_collider()
		if body and body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(38.0, global_position)
			Hitstop.freeze(0.14)


func force_telegraph() -> void:
	_ensure_arrow()
	_start_telegraph()
	_timer = 999.0


func _start_telegraph() -> void:
	_state = State.TELEGRAPH
	_timer = 1.15
	if _player:
		var flat := _player.global_position - global_position
		flat.y = 0
		if flat.length_squared() > 0.01:
			_charge_dir = Vector3(signf(flat.x), 0, 0)
			if absf(flat.x) < 1.0:
				_charge_dir = Vector3.RIGHT if randf() > 0.5 else Vector3.LEFT
		else:
			_charge_dir = Vector3.RIGHT if randf() > 0.5 else Vector3.LEFT
	else:
		_charge_dir = Vector3.RIGHT if randf() > 0.5 else Vector3.LEFT
	_arrow.rotation.y = atan2(_charge_dir.z, _charge_dir.x)
	AudioManager.play_sfx("charge_warn")


func _start_charge() -> void:
	_state = State.CHARGE
	_timer = 1.0
	AudioManager.play_sfx("charge")


func die(from_pos: Vector3) -> void:
	var pickup := preload("res://scenes/pickups/gear_pickup.tscn").instantiate()
	pickup.set_meta("bonus_tier", 2)
	get_tree().current_scene.add_child(pickup)
	pickup.global_position = global_position
	super.die(from_pos)