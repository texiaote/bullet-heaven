extends Node3D

func _ready() -> void:
	_add_dashed_center_line()


func _add_dashed_center_line() -> void:
	var road := get_node_or_null("Road")
	if road == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.82, 0.15, 1)
	mat.emission_enabled = true
	mat.emission = Color(0.9, 0.75, 0.1)
	mat.emission_energy_multiplier = 0.4
	for i in 6:
		var dash := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.8, 0.02, 0.12)
		dash.mesh = mesh
		dash.material_override = mat
		dash.position = Vector3(-9 + i * 3.6, 0.12, 0)
		road.add_child(dash)