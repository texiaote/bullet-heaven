extends CanvasLayer

@onready var panel: PanelContainer = $Panel
@onready var buttons: VBoxContainer = $Panel/VBox/Choices


func _ready() -> void:
	add_to_group("level_up_ui")
	panel.visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func show_pick(_lvl: int) -> void:
	panel.visible = true
	for c in buttons.get_children():
		c.queue_free()
	var options := _generate_options()
	for idx in range(options.size()):
		var opt: Dictionary = options[idx]
		var btn := Button.new()
		btn.text = "%d. %s" % [idx + 1, opt["label"]]
		btn.pressed.connect(_on_pick.bind(opt))
		buttons.add_child(btn)


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event is InputEventKey and event.pressed:
		var key_ev := event as InputEventKey
		var k: int = key_ev.keycode
		if k >= KEY_1 and k <= KEY_3:
			var pick_idx: int = k - KEY_1
			if pick_idx < buttons.get_child_count():
				(buttons.get_child(pick_idx) as BaseButton).pressed.emit()


func _generate_options() -> Array:
	var types := [WeaponData.Type.HUAN_REN, WeaponData.Type.ZHUI_HUO, WeaponData.Type.CI_LANG]
	types.shuffle()
	var out: Array = []
	for i in 3:
		var t: WeaponData.Type = types[i % types.size()]
		var is_up := randf() > 0.4
		var label: String
		if is_up:
			label = "强化 %s" % WeaponData.type_name(t)
			out.append({"type": t, "level": 2, "label": label, "upgrade": true})
		else:
			label = "获得 %s" % WeaponData.type_name(t)
			out.append({"type": t, "level": 1, "label": label, "upgrade": false})
	return out


func _on_pick(opt: Dictionary) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_node("WeaponController"):
		player.get_node("WeaponController").equip_weapon(opt["type"], opt.get("level", 1))
	panel.visible = false
	GameManager.on_level_up_resolved()
	AudioManager.play_sfx("levelup")