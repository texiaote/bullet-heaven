extends Node3D

func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.12
	m.height = 0.24
	mesh.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 1)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.95, 0.85)
	mat.emission_energy_multiplier = 8.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.85
	mesh.material_override = mat
	add_child(mesh)
	var tween := create_tween()
	tween.tween_property(mesh, "scale", Vector3(2.2, 2.2, 2.2), 0.12)
	tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.12)
	tween.tween_callback(queue_free)