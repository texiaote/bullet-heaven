extends Area3D

var _tier: int = 1
var _t: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body)
	if has_meta("bonus_tier"):
		_tier = get_meta("bonus_tier")
	collision_layer = 8
	collision_mask = 1


func _process(delta: float) -> void:
	_t += delta
	rotation.y += delta * 2.2
	var s := 1.0 + sin(_t * 5.0) * 0.08
	scale = Vector3.ONE * s
	position.y = 0.45 + sin(_t * 4.0) * 0.06


func _on_body(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	var wc := body.get_node_or_null("WeaponController") as WeaponController
	if wc == null:
		return
	var options := _roll_options()
	if options.size() > 0:
		wc.equip_weapon(options[0].type, options[0].level)
	AudioManager.play_sfx("pickup")
	Hitstop.freeze(0.04)
	queue_free()


func _roll_options() -> Array:
	var types := [WeaponData.Type.HUAN_REN, WeaponData.Type.ZHUI_HUO, WeaponData.Type.CI_LANG]
	types.shuffle()
	var t: WeaponData.Type = types[0]
	var lvl := 1 + _tier
	return [{"type": t, "level": lvl}]