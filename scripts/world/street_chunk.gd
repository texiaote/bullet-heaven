extends Node3D

const MAT_WET := preload("res://materials/asphalt_wet.tres")
const PF := preload("res://scripts/visual/prop_factory.gd")

var _seed: int = 0


func _ready() -> void:
	_seed = hash(global_position)
	_build_road()
	_add_dashed_center_line()
	_build_north_buildings()
	_build_south_cars_and_curbs()
	_build_lamps_and_fires()


func _build_road() -> void:
	var road := StaticBody3D.new()
	road.name = "Road"
	road.collision_layer = 4
	road.add_to_group("ground")
	add_child(road)
	road.position = Vector3(12, -0.05, 0)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(24, 0.15, 14)
	col.shape = shape
	road.add_child(col)
	var mesh_i := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(24, 0.12, 14)
	mesh_i.mesh = mesh
	mesh_i.material_override = MAT_WET
	road.add_child(mesh_i)
	# 人行道条（南侧略宽，占画面下边）
	for z_off in [-6.8, 6.2]:
		var walk := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(24, 0.08, 1.4)
		walk.mesh = wm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.19, 0.21)
		mat.roughness = 0.9
		walk.material_override = mat
		walk.position = Vector3(0, 0.06, z_off)
		road.add_child(walk)


func _add_dashed_center_line() -> void:
	var road := get_node("Road")
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.96, 0.84, 0.18, 1)
	mat.emission_enabled = true
	mat.emission = Color(0.92, 0.78, 0.12)
	mat.emission_energy_multiplier = 0.5
	for i in 12:
		var dash := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.4, 0.015, 0.14)
		dash.mesh = mesh
		dash.material_override = mat
		dash.position = Vector3(-11 + i * 1.95, 0.08, 0)
		road.add_child(dash)


func _build_north_buildings() -> void:
	var row := Node3D.new()
	row.name = "BuildingsNorth"
	add_child(row)
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var spans := [3.8, 5.2, 4.6, 5.0, 4.2]
	var x := 1.5
	for span in spans:
		var h := rng.randf_range(2.4, 3.6)
		var b: StaticBody3D = PF.make_building_facade(span, h)
		b.position = Vector3(x + span * 0.5, 0, 6.2)
		row.add_child(b)
		x += span + 0.35


func _build_south_cars_and_curbs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 7
	var cars := Node3D.new()
	cars.name = "CarsSouth"
	add_child(cars)
	var positions := [4.0, 9.5, 14.5, 19.0]
	for px in positions:
		if rng.randf() < 0.15:
			continue
		var car: StaticBody3D = PF.make_wrecked_car(rng.randf() > 0.35)
		car.position = Vector3(px, 0, -5.8 - rng.randf_range(0, 0.6))
		car.rotation_degrees.y = rng.randf_range(-6, 6)
		cars.add_child(car)


func _build_lamps_and_fires() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 33
	for i in 3:
		var lamp: Node3D = PF.make_street_lamp()
		lamp.position = Vector3(3 + i * 7.5, 0, 2.2)
		add_child(lamp)
	if rng.randf() > 0.4:
		var fire := _make_barrel_fire()
		fire.position = Vector3(rng.randf_range(5, 18), 0, -2.5)
		add_child(fire)


func _make_barrel_fire() -> Node3D:
	var root := Node3D.new()
	var barrel := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.height = 0.65
	bm.top_radius = 0.32
	bm.bottom_radius = 0.36
	barrel.mesh = bm
	barrel.material_override = preload("res://materials/car_wreck.tres")
	barrel.position.y = 0.32
	root.add_child(barrel)
	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.25
	flame.mesh = fm
	flame.material_override = preload("res://materials/fire_embers.tres")
	flame.position.y = 0.82
	root.add_child(flame)
	var light := OmniLight3D.new()
	light.light_color = Color(1, 0.42, 0.12)
	light.light_energy = 0.85
	light.omni_range = 7.0
	light.position.y = 0.85
	root.add_child(light)
	return root