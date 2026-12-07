extends CharacterBody3D

const SPEED := 5.8
const KNOCKBACK_DECAY := 8.0

@export var max_hp: float = 100.0
var hp: float = 100.0
var knockback := Vector3.ZERO
var _flash: float = 0.0
var invulnerable: bool = false

@onready var visual: Node3D = $Visual
@onready var weapons: WeaponController = $WeaponController
var camera: Camera3D


func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	weapons.setup(self)
	camera = get_tree().get_first_node_in_group("combat_camera") as Camera3D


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
	var moving := velocity.length() > 0.15
	if visual and visual.has_method("set_moving"):
		visual.call("set_moving", moving, delta, 1.0)
	if moving:
		var flat := Vector3(velocity.x, 0, velocity.z).normalized()
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(flat.x, flat.z), delta * 12.0)
	_flash = maxf(0.0, _flash - delta)
	_update_flash()


func take_damage(amount: float, from_pos: Vector3) -> void:
	if invulnerable or hp <= 0.0:
		return
	hp -= amount
	_flash = 0.18
	var away := (global_position - from_pos).normalized()
	knockback = away * 5.0 + Vector3(0, 0.15, 0)
	Hitstop.freeze(0.06)
	AudioManager.play_sfx("hurt")
	get_tree().call_group("hud", "set_hp", hp, max_hp)
	get_tree().call_group("hud", "set_hurt_vignette", 1.0)
	if camera and camera.has_method("add_shake"):
		camera.call("add_shake", 0.35)
	if hp <= 0:
		die()


func die() -> void:
	GameManager.end_run(false)
	get_tree().call_group("game_over_ui", "show_result", false)


func _update_flash() -> void:
	_apply_emission(visual, 2.5 if _flash > 0 else 0.35)


func _apply_emission(n: Node, energy: float) -> void:
	if n is MeshInstance3D:
		var mat := n.get_active_material(0) as StandardMaterial3D
		if mat and mat.emission_enabled:
			mat.emission_energy_multiplier = energy
	for ch in n.get_children():
		_apply_emission(ch, energy)