extends Node

@export var wait_sec: float = 4.0
@export var out_path: String = "user://capture.png"

var _start_ms: int = 0
var _done: bool = false


func _ready() -> void:
	_start_ms = Time.get_ticks_msec()
	print("CAPTURE_START wait=", wait_sec, " out=", out_path)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _done:
		return
	var elapsed := (Time.get_ticks_msec() - _start_ms) / 1000.0
	if elapsed < wait_sec:
		return
	_done = true
	var tex := get_viewport().get_texture()
	if tex == null:
		push_error("CAPTURE_FAIL no texture")
		get_tree().quit(1)
		return
	var img := tex.get_image()
	var path := out_path
	if not path.begins_with("/"):
		path = ProjectSettings.globalize_path(path)
	var err := img.save_png(path)
	print("CAPTURE_SAVED:", path, " err=", err, " size=", img.get_size())
	get_tree().quit(0)