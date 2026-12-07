extends Node3D

const CHUNK_SCENE := preload("res://scenes/world/street_chunk.tscn")
const CHUNK_SIZE := 24.0
const KEEP_RADIUS := 3

var _chunks: Dictionary = {}
var _player: Node3D


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")


func _process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		return
	var cx := int(floor(_player.global_position.x / CHUNK_SIZE))
	var cz := int(floor(_player.global_position.z / CHUNK_SIZE))
	for dx in range(-KEEP_RADIUS, KEEP_RADIUS + 1):
		for dz in range(-KEEP_RADIUS, KEEP_RADIUS + 1):
			var key := Vector2i(cx + dx, cz + dz)
			if not _chunks.has(key):
				_spawn_chunk(key)
	for key in _chunks.keys():
		if abs(key.x - cx) > KEEP_RADIUS + 1 or abs(key.y - cz) > KEEP_RADIUS + 1:
			_chunks[key].queue_free()
			_chunks.erase(key)


func _spawn_chunk(grid: Vector2i) -> void:
	var chunk := CHUNK_SCENE.instantiate()
	add_child(chunk)
	chunk.position = Vector3(grid.x * CHUNK_SIZE, 0, grid.y * CHUNK_SIZE)
	_chunks[grid] = chunk