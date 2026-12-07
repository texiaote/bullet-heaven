extends EnemyBase

enum State { IDLE, TELEGRAPH, CHARGE }

var _state: State = State.IDLE
var _charge_dir := Vector3.RIGHT
var _timer: float = 0.0
var _arrow: MeshInstance3D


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
	mesh.size = Vector3(12, 0.05, 1.2)
	_arrow.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.85, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.8, 0.1)
	mat.emission_energy_multiplier = 1.5
	_arrow.material_override = mat
	add_child(_arrow)
	_arrow.position = Vector3(0, 0.08, 0)


func _physics_process(delta: float) -> void:
	if _dying:
		return
	_timer -= delta
	_arrow.visible = _state == State.TELEGRAPH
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
			velocity = _charge_dir * 14.0
			move_and_slide()
			if _timer <= 0:
				_state = State.IDLE
				_timer = 2.5


func _start_telegraph() -> void:
	_state = State.TELEGRAPH
	_timer = 1.0
	_charge_dir = Vector3.RIGHT if randf() > 0.5 else Vector3.LEFT
	_arrow.rotation.y = atan2(_charge_dir.z, _charge_dir.x)
	AudioManager.play_sfx("charge_warn")


func _start_charge() -> void:
	_state = State.CHARGE
	_timer = 0.9
	AudioManager.play_sfx("charge")


func die(from_pos: Vector3) -> void:
	var pickup := preload("res://scenes/pickups/gear_pickup.tscn").instantiate()
	pickup.set_meta("bonus_tier", 2)
	get_tree().current_scene.add_child(pickup)
	pickup.global_position = global_position
	super.die(from_pos)