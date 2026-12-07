extends CharacterBody3D

const SPEED := 5.5
const KNOCKBACK_DECAY := 8.0

@export var max_hp: float = 100.0
var hp: float = 100.0
var knockback := Vector3.ZERO
var _walk_phase: float = 0.0
var _flash: float = 0.0
var _hurt_vignette: float = 0.0

@onready var mesh: Node3D = $Visual
@onready var weapons: WeaponController = $WeaponController


func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	weapons.setup(self)


func reset_player() -> void:
	hp = max_hp
	knockback = Vector3.ZERO
	global_position = Vector3.ZERO
	weapons.setup(self)


func _physics_process(delta: float) -> void:
	if not GameManager.is_running:
		return
	var input_dir := Vector3.ZERO
	if not GameManager.is_paused_levelup:
		input_dir = Vector3(
			Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
			0,
			Input.get_action_strength("move_down") - Input.get_action_strength("move_up"),
		)
		if input_dir.length_squared() > 1.0:
			input_dir = input_dir.normalized()
	knockback = knockback.lerp(Vector3.ZERO, delta * KNOCKBACK_DECAY)
	velocity = input_dir * SPEED + knockback
	move_and_slide()
	if velocity.length() > 0.1:
		_walk_phase += delta * 10.0
		var bob := sin(_walk_phase) * 0.06
		if mesh:
			mesh.position.y = 0.9 + bob
		var flat := Vector3(velocity.x, 0, velocity.z)
		if flat.length_squared() > 0.01:
			mesh.rotation.y = lerp_angle(mesh.rotation.y, atan2(flat.x, flat.z), delta * 12.0)
	elif mesh:
		mesh.position.y = lerp(mesh.position.y, 0.9, delta * 8.0)
	_flash = maxf(0.0, _flash - delta)
	_hurt_vignette = maxf(0.0, _hurt_vignette - delta * 0.5)
	_update_flash()


func take_damage(amount: float, from_pos: Vector3) -> void:
	hp -= amount
	_hurt_vignette = 1.0
	_flash = 0.2
	var away := (global_position - from_pos).normalized()
	knockback = away * 4.0 + Vector3(0, 0.2, 0)
	Hitstop.freeze(0.06)
	AudioManager.play_sfx("hurt")
	get_tree().call_group("hud", "set_hp", hp, max_hp)
	get_tree().call_group("hud", "set_hurt_vignette", 1.0)
	if hp <= 0:
		die()


func die() -> void:
	GameManager.end_run(false)
	get_tree().call_group("game_over_ui", "show_result", false)


func _update_flash() -> void:
	for c in mesh.get_children():
		if c is MeshInstance3D:
			var mat := c.get_active_material(0) as StandardMaterial3D
			if mat:
				mat.emission_energy_multiplier = 2.0 if _flash > 0 else 0.0