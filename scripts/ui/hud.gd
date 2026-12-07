extends CanvasLayer

@onready var lbl_level: Label = $TopBar/PadL/Level
@onready var lbl_hp: Label = $TopBar/PadR/Stats/HP
@onready var lbl_timer: Label = $TopBar/PadC/CenterTimer
@onready var lbl_kills: Label = $TopBar/PadR/Stats/Kills
@onready var slots: VBoxContainer = $WeaponSlots/Slots
@onready var vignette: ColorRect = $Vignette

var _vig: float = 0.0


func _ready() -> void:
	add_to_group("hud")
	GameManager.run_time_changed.connect(_on_time)
	GameManager.kills_changed.connect(_on_kills)
	GameManager.level_changed.connect(_on_level)
	var player := get_tree().get_first_node_in_group("player")
	if player:
		set_hp(player.hp, player.max_hp)


func _on_time(sec: float, _phase: int) -> void:
	lbl_timer.text = "救援到来  %s" % GameManager.format_countdown(sec)


func _on_kills(c: int) -> void:
	lbl_kills.text = "击杀 %d" % c


func _on_level(l: int, xp: int, need: int) -> void:
	lbl_level.text = "等级 %d  经验 %d/%d" % [l, xp, need]


func set_hp(hp: float, max_hp: float) -> void:
	lbl_hp.text = "生命 %d/%d" % [int(hp), int(max_hp)]


func _on_slots(slots_arr: Array) -> void:
	for c in slots.get_children():
		c.queue_free()
	for i in slots_arr.size():
		var lbl := Label.new()
		lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 1))
		lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		lbl.add_theme_constant_override("outline_size", 3)
		if slots_arr[i] == null:
			lbl.text = "[%d] 空" % (i + 1)
			lbl.modulate = Color(0.75, 0.78, 0.85)
		else:
			var w: WeaponData = slots_arr[i]
			lbl.text = "[%d] %s Lv%d" % [i + 1, WeaponData.type_name(w.type), w.level]
		slots.add_child(lbl)


func _process(delta: float) -> void:
	_vig = maxf(0.0, _vig - delta * 1.4)
	if vignette:
		vignette.color = Color(0.55, 0.0, 0.0, _vig * 0.42)


func set_hurt_vignette(a: float) -> void:
	_vig = maxf(_vig, a)