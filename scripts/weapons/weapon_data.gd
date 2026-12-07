extends RefCounted
class_name WeaponData

enum Type { HUAN_REN, ZHUI_HUO, CI_LANG }

const NAMES := {
	Type.HUAN_REN: "环刃",
	Type.ZHUI_HUO: "坠火",
	Type.CI_LANG: "刺浪",
}

static func type_name(t: Type) -> String:
	return NAMES.get(t, "?")


static func base_power(t: Type) -> float:
	match t:
		Type.HUAN_REN:
			return 1.0
		Type.ZHUI_HUO:
			return 1.2
		Type.CI_LANG:
			return 1.1
	return 1.0


func _init(t: Type = Type.HUAN_REN, lvl: int = 1) -> void:
	type = t
	level = lvl


var type: Type = Type.HUAN_REN
var level: int = 1


func power_score() -> float:
	return base_power(type) * (1.0 + (level - 1) * 0.35)


func duplicate_weapon() -> WeaponData:
	var w := WeaponData.new(type, level)
	return w