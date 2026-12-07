extends Node
## 全局游戏状态：时间轴、阶段、击杀、调试时间

signal run_time_changed(seconds_left: float, phase: int)
signal kills_changed(count: int)
signal level_changed(level: int, xp: int, xp_need: int)
signal phase_changed(phase: int)
signal run_ended(victory: bool, stats: Dictionary)
signal debug_message(text: String)

enum Phase { SETTLE, GROUPS, TIDES, SIEGE, RESCUE }

const RUN_DURATION := 30.0 * 60.0
const PHASE_BOUNDS := {
	Phase.SETTLE: [0.0, 6.0 * 60.0],
	Phase.GROUPS: [6.0 * 60.0, 14.0 * 60.0],
	Phase.TIDES: [14.0 * 60.0, 22.0 * 60.0],
	Phase.SIEGE: [22.0 * 60.0, 28.0 * 60.0],
	Phase.RESCUE: [28.0 * 60.0, RUN_DURATION],
}

var elapsed: float = 0.0
var time_scale_debug: float = 1.0
var kills: int = 0
var level: int = 1
var xp: int = 0
var xp_to_next: int = 5
var is_running: bool = false
var is_paused_levelup: bool = false
var current_phase: Phase = Phase.SETTLE
var boss_charge_spawned: bool = false
var boss_giant_spawned: bool = false
var rescue_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func start_run() -> void:
	elapsed = 0.0
	kills = 0
	level = 1
	xp = 0
	xp_to_next = 5
	is_running = true
	is_paused_levelup = false
	current_phase = Phase.SETTLE
	boss_charge_spawned = false
	boss_giant_spawned = false
	rescue_active = false
	time_scale_debug = maxf(time_scale_debug, 0.01)
	_emit_all()


func stop_run() -> void:
	is_running = false


func seconds_remaining() -> float:
	return maxf(0.0, RUN_DURATION - elapsed)


func get_phase() -> Phase:
	var t := elapsed
	if t < PHASE_BOUNDS[Phase.SETTLE][1]:
		return Phase.SETTLE
	if t < PHASE_BOUNDS[Phase.GROUPS][1]:
		return Phase.GROUPS
	if t < PHASE_BOUNDS[Phase.TIDES][1]:
		return Phase.TIDES
	if t < PHASE_BOUNDS[Phase.SIEGE][1]:
		return Phase.SIEGE
	return Phase.RESCUE


func _process(delta: float) -> void:
	if not is_running or is_paused_levelup:
		return
	var dt := delta * time_scale_debug
	elapsed += dt
	var np := get_phase()
	if np != current_phase:
		current_phase = np
		phase_changed.emit(current_phase)
		if current_phase == Phase.RESCUE:
			rescue_active = true
	run_time_changed.emit(seconds_remaining(), current_phase)
	if elapsed >= RUN_DURATION:
		stop_run()


func add_kill(is_elite: bool = false) -> void:
	kills += 1
	kills_changed.emit(kills)
	var xp_gain := 3 if is_elite else 1
	add_xp(xp_gain)


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = int(5 + level * 3)
		is_paused_levelup = true
		get_tree().call_group("level_up_ui", "show_pick", level)
	level_changed.emit(level, xp, xp_to_next)


func on_level_up_resolved() -> void:
	is_paused_levelup = false


func end_run(victory: bool) -> void:
	if not is_running:
		return
	stop_run()
	var stats := {
		"elapsed": elapsed,
		"kills": kills,
		"level": level,
		"victory": victory,
	}
	run_ended.emit(victory, stats)


func format_countdown(sec: float) -> String:
	var s := int(ceil(sec))
	var m := s / 60
	var r := s % 60
	return "%02d:%02d" % [m, r]


func _emit_all() -> void:
	run_time_changed.emit(seconds_remaining(), current_phase)
	kills_changed.emit(kills)
	level_changed.emit(level, xp, xp_to_next)


func zombie_soft_cap() -> int:
	match current_phase:
		Phase.SETTLE:
			return 28
		Phase.GROUPS:
			return 48
		Phase.TIDES:
			return 72
		Phase.SIEGE:
			return 92
		Phase.RESCUE:
			return 100
	return 40


func debug_set_time(seconds: float) -> void:
	elapsed = clampf(seconds, 0.0, RUN_DURATION - 0.1)
	current_phase = get_phase()
	rescue_active = current_phase == Phase.RESCUE
	boss_charge_spawned = elapsed >= 14.0 * 60.0
	boss_giant_spawned = elapsed >= 22.0 * 60.0
	run_time_changed.emit(seconds_remaining(), current_phase)
	debug_message.emit("时间跳转: %s" % format_countdown(seconds_remaining()))