extends Node3D
class_name WeaponController

const SLOT_COUNT := 3

signal slots_changed(slots: Array)

var slots: Array = [null, null, null]
var _player: Node3D
var _huan_scene: PackedScene
var _zhui_scene: PackedScene
var _ci_scene: PackedScene


func setup(player: Node3D) -> void:
	_player = player
	_huan_scene = preload("res://scenes/weapons/huan_ren.tscn")
	_zhui_scene = preload("res://scenes/weapons/zhui_huo.tscn")
	_ci_scene = preload("res://scenes/weapons/ci_lang.tscn")
	equip_weapon(WeaponData.Type.HUAN_REN, 1)
	slots_changed.emit(slots)


func equip_weapon(wtype: WeaponData.Type, lvl: int = 1) -> void:
	for i in SLOT_COUNT:
		if slots[i] != null and slots[i].type == wtype:
			slots[i].level = max(slots[i].level, lvl)
			_refresh_instances()
			slots_changed.emit(slots)
			return
	for i in SLOT_COUNT:
		if slots[i] == null:
			slots[i] = WeaponData.new(wtype, lvl)
			_refresh_instances()
			slots_changed.emit(slots)
			return
	var weakest_i := 0
	var weakest_p := 999.0
	for i in SLOT_COUNT:
		var p: float = slots[i].power_score()
		if p < weakest_p:
			weakest_p = p
			weakest_i = i
	slots[weakest_i] = WeaponData.new(wtype, lvl)
	_refresh_instances()
	slots_changed.emit(slots)


func upgrade_random_or_new(options: Array) -> void:
	for opt in options:
		equip_weapon(opt["type"], opt.get("level", 1))


func _refresh_instances() -> void:
	for c in get_children():
		c.queue_free()
	for slot in slots:
		if slot == null:
			continue
		var inst: Node3D
		match slot.type:
			WeaponData.Type.HUAN_REN:
				inst = _huan_scene.instantiate()
			WeaponData.Type.ZHUI_HUO:
				inst = _zhui_scene.instantiate()
			WeaponData.Type.CI_LANG:
				inst = _ci_scene.instantiate()
			_:
				continue
		add_child(inst)
		if inst.has_method("setup"):
			inst.setup(_player, slot.level)