extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var debug_label: Label = $DebugLayer/Label


func _ready() -> void:
	GameManager.start_run()
	var dbg_time := OS.get_environment("BH_DEBUG_TIME")
	if dbg_time != "":
		GameManager.debug_set_time(dbg_time.to_float())
	_setup_camera()
	GameManager.debug_message.connect(_on_debug)
	call_deferred("_connect_hud")
	var cap_env := OS.get_environment("BH_CAPTURE")
	if cap_env != "":
		var cap: Node = load("res://scripts/tools/capture_screenshot.gd").new()
		cap.set("out_path", cap_env)
		var wait_env := OS.get_environment("BH_CAPTURE_WAIT")
		cap.set("wait_sec", wait_env.to_float() if wait_env != "" else 6.0)
		add_child(cap)


func _connect_hud() -> void:
	if player and player.has_node("WeaponController"):
		var wc: WeaponController = player.get_node("WeaponController")
		wc.slots_changed.connect(_on_weapon_slots)
		_on_weapon_slots(wc.slots)
	if player:
		get_tree().call_group("hud", "set_hp", player.hp, player.max_hp)


func _setup_camera() -> void:
	var cam := player.get_node_or_null("Camera3D") as Camera3D
	if cam == null:
		return
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 22.0
	cam.position = Vector3(0, 28, -16)
	cam.rotation_degrees = Vector3(-58, 0, 0)


func _on_weapon_slots(slots: Array) -> void:
	get_tree().call_group("hud", "_on_slots", slots)


func _on_debug(t: String) -> void:
	if debug_label:
		debug_label.text = t


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_BRACKETLEFT:
				GameManager.time_scale_debug = clampf(GameManager.time_scale_debug * 0.5, 0.25, 8.0)
				Engine.time_scale = GameManager.time_scale_debug
				_on_debug("时间倍率 %.2fx" % GameManager.time_scale_debug)
			KEY_BRACKETRIGHT:
				GameManager.time_scale_debug = clampf(GameManager.time_scale_debug * 2.0, 0.25, 8.0)
				Engine.time_scale = GameManager.time_scale_debug
				_on_debug("时间倍率 %.2fx" % GameManager.time_scale_debug)
			KEY_1:
				GameManager.debug_set_time(0)
			KEY_2:
				GameManager.debug_set_time(6 * 60)
			KEY_3:
				GameManager.debug_set_time(14 * 60)
			KEY_4:
				GameManager.debug_set_time(22 * 60)
			KEY_5:
				GameManager.debug_set_time(28 * 60)
			KEY_F1:
				$DebugLayer.visible = not $DebugLayer.visible