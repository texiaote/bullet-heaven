extends CanvasLayer

@onready var panel: PanelContainer = $Panel
@onready var title: Label = $Panel/VBox/Title
@onready var stats: Label = $Panel/VBox/Stats
@onready var btn: Button = $Panel/VBox/Restart


func _ready() -> void:
	add_to_group("game_over_ui")
	panel.visible = false
	btn.pressed.connect(_on_restart)
	process_mode = Node.PROCESS_MODE_ALWAYS


func show_result(victory: bool) -> void:
	panel.visible = true
	title.text = "获救" if victory else "你被淹没了"
	var g := GameManager
	stats.text = "存活 %s\n击杀 %d\n等级 %d" % [
		GameManager.format_countdown(GameManager.RUN_DURATION - g.elapsed),
		g.kills,
		g.level,
	]


func _on_restart() -> void:
	get_tree().reload_current_scene()