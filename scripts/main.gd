extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var debug_label: Label = $DebugLayer/Label


func _ready() -> void:
	GameManager.start_run()
	var dbg_time := OS.get_environment("BH_DEBUG_TIME")
	if dbg_time != "":
		GameManager.debug_set_time(dbg_time.to_float())
	_disable_player_camera()
	GameManager.debug_message.connect(_on_debug)
	call_deferred("_connect_hud")
	call_deferred("_screenshot_setup")
	var cap_env := OS.get_environment("BH_CAPTURE")
	if cap_env != "":
		var cap: Node = load("res://scripts/tools/capture_screenshot.gd").new()
		cap.set("out_path", cap_env)
		var wait_env := OS.get_environment("BH_CAPTURE_WAIT")
		cap.set("wait_sec", wait_env.to_float() if wait_env != "" else 6.0)
		add_child(cap)


func _disable_player_camera() -> void:
	if player:
		var pc := player.get_node_or_null("Camera3D") as Camera3D
		if pc:
			pc.current = false
			pc.queue_free()


func _screenshot_setup() -> void:
	var mode := OS.get_environment("BH_SHOT")
	if mode == "":
		return
	GameManager.time_scale_debug = 1.0
	Engine.time_scale = 1.0
	if player:
		player.invulnerable = true
	get_tree().create_timer(0.4).timeout.connect(_delayed_shot_setup.bind(mode))


func _delayed_shot_setup(mode: String) -> void:
	match mode:
		"combat":
			GameManager.debug_set_time(360.0)
			_ring_spawn(18, 4.5)
		"hud_combat":
			GameManager.debug_set_time(360.0)
			_ring_spawn(16, 4.5)
		"levelup":
			GameManager.debug_set_time(360.0)
			_ring_spawn(8, 6.0)
			GameManager.is_paused_levelup = true
			get_tree().call_group("level_up_ui", "show_pick", 3)
		"boss_charge":
			GameManager.debug_set_time(14.0 * 60.0 + 8.0)
			_ring_spawn(10, 6.0)
			_spawn_demo_boss("charge")
		"boss_giant":
			GameManager.debug_set_time(22.0 * 60.0 + 8.0)
			_ring_spawn(14, 6.5)
			_spawn_demo_boss("giant")
		"pickup":
			GameManager.debug_set_time(420.0)
			_spawn_demo_pickup()
			_ring_spawn(8, 5.5)


func _ring_spawn(n: int, radius: float = 7.0) -> void:
	var pool := get_tree().get_first_node_in_group("enemy_pool")
	if pool == null or player == null:
		return
	for i in n:
		var ang := float(i) / float(n) * TAU
		var pos := player.global_position + Vector3(cos(ang) * radius, 0, sin(ang) * radius * 0.65)
		pool.spawn_at(pos, {"elite": i % 4 == 0, "max_hp": 22.0})


func _spawn_demo_boss(kind: String) -> void:
	if player == null:
		return
	var pool := get_tree().get_first_node_in_group("enemy_pool")
	if pool == null:
		return
	pool.spawn_boss_at(player.global_position + Vector3(6.5, 0, 1.2), kind)
	if kind == "charge":
		for n in get_tree().get_nodes_in_group("boss"):
			if n.has_method("force_telegraph"):
				n.call("force_telegraph")


func _spawn_demo_pickup() -> void:
	var p := preload("res://scenes/pickups/gear_pickup.tscn").instantiate()
	add_child(p)
	p.global_position = player.global_position + Vector3(2.2, 0.5, 1.8)


func _connect_hud() -> void:
	if player and player.has_node("WeaponController"):
		var wc: WeaponController = player.get_node("WeaponController")
		wc.slots_changed.connect(_on_weapon_slots)
		_on_weapon_slots(wc.slots)
	if player:
		get_tree().call_group("hud", "set_hp", player.hp, player.max_hp)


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