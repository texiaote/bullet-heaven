extends Node3D

const MAT_WET := preload("res://materials/asphalt_wet.tres")
const MAT_BUILD := preload("res://materials/building_facade.tres")
const MAT_WINDOW := preload("res://materials/window_glow.tres")
const MAT_CAR := preload("res://materials/car_wreck.tres")
const MAT_HEAD := preload("res://materials/headlight_glow.tres")
const MAT_FIRE := preload("res://materials/fire_embers.tres")

var _seed: int = 0


func _ready() -> void:
	_seed = hash(global_position)
	_add_dashed_center_line()
	_touch_road_material()
	_enrich_buildings()
	_enrich_cars()
	_add_curbs()
	_maybe_brazier()
	_add_extra_lamp()


func _touch_road_material() -> void:
	var road := get_node_or_null("Road/MeshInstance3D") as MeshInstance3D
	if road:
		road.material_override = MAT_WET


func _add_dashed_center_line() -> void:
	var road := get_node_or_null("Road")
	if road == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.82, 0.15, 1)
	mat.emission_enabled = true
	mat.emission = Color(0.9, 0.75, 0.1)
	mat.emission_energy_multiplier = 0.55
	for i in 6:
		var dash := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.8, 0.02, 0.12)
		dash.mesh = mesh
		dash.material_override = mat
		dash.position = Vector3(-9 + i * 3.6, 0.12, 0)
		road.add_child(dash)


func _enrich_buildings() -> void:
	var buildings := get_node_or_null("Buildings")
	if buildings == null:
		return
	for b in buildings.get_children():
		if b is StaticBody3D:
			var mi := b.get_node_or_null("MeshInstance3D") as MeshInstance3D
			if mi:
				mi.material_override = MAT_BUILD
			_add_windows(b)


func _add_windows(building: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + int(building.position.x * 10)
	for row in 3:
		for col in 2:
			if rng.randf() < 0.35:
				continue
			var w := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.55, 0.7, 0.08)
			w.mesh = mesh
			w.material_override = MAT_WINDOW if rng.randf() > 0.25 else MAT_BUILD
			w.position = Vector3(-1.0 + col * 1.3, -1.2 + row * 1.4, 1.05)
			building.add_child(w)


func _enrich_cars() -> void:
	var cars := get_node_or_null("Cars")
	if cars == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for i in cars.get_child_count():
		var car := cars.get_child(i)
		_style_wreck_car(car as Node3D, rng.randf() > 0.4, rng)


func _style_wreck_car(car: Node3D, lights_on: bool, rng: RandomNumberGenerator) -> void:
	var body := car.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if body:
		body.material_override = MAT_CAR
	# Cabin
	var cabin := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(1.2, 0.55, 0.95)
	cabin.mesh = cm
	cabin.material_override = MAT_CAR
	cabin.position = Vector3(0, 0.35, 0)
	car.add_child(cabin)
	if lights_on:
		for side in [-1, 1]:
			var hl := MeshInstance3D.new()
			var hm := BoxMesh.new()
			hm.size = Vector3(0.18, 0.12, 0.1)
			hl.mesh = hm
			hl.material_override = MAT_HEAD
			hl.position = Vector3(side * 1.05, 0.2, 0.35)
			car.add_child(hl)
		var pl := OmniLight3D.new()
		pl.light_color = Color(1, 0.82, 0.55)
		pl.light_energy = 0.35
		pl.omni_range = 5.0
		pl.position = Vector3(0.8, 0.3, 0.4)
		car.add_child(pl)


func _add_curbs() -> void:
	var road := get_node_or_null("Road")
	if road == null:
		return
	var curb_mat := StandardMaterial3D.new()
	curb_mat.albedo_color = Color(0.22, 0.23, 0.25)
	for z in [-7.6, 7.6]:
		var curb := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(24, 0.25, 0.5)
		curb.mesh = mesh
		curb.material_override = curb_mat
		curb.position = Vector3(0, 0.08, z)
		road.add_child(curb)


func _maybe_brazier() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	if rng.randf() > 0.38:
		return
	var fire_root := Node3D.new()
	fire_root.position = Vector3(rng.randf_range(3, 20), 0, rng.randf_range(-5, 5))
	add_child(fire_root)
	var barrel := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.height = 0.7
	bm.top_radius = 0.35
	bm.bottom_radius = 0.4
	barrel.mesh = bm
	barrel.material_override = MAT_CAR
	barrel.position.y = 0.35
	fire_root.add_child(barrel)
	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.28
	fm.height = 0.5
	flame.mesh = fm
	flame.material_override = MAT_FIRE
	flame.position.y = 0.85
	fire_root.add_child(flame)
	var light := OmniLight3D.new()
	light.light_color = Color(1, 0.45, 0.15)
	light.light_energy = 0.9
	light.omni_range = 7.0
	light.position.y = 0.9
	fire_root.add_child(light)


func _add_extra_lamp() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 99
	var lamp := Node3D.new()
	lamp.position = Vector3(rng.randf_range(2, 22), 0, rng.randf_range(-4, 5))
	add_child(lamp)
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.height = 3.6
	pm.top_radius = 0.06
	pm.bottom_radius = 0.08
	pole.mesh = pm
	pole.position.y = 1.8
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.12, 0.12, 0.14)
	pole.material_override = pole_mat
	lamp.add_child(pole)
	var arm := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(0.8, 0.08, 0.08)
	arm.mesh = am
	arm.position = Vector3(0.35, 3.55, 0)
	arm.material_override = pole_mat
	lamp.add_child(arm)
	var bulb := OmniLight3D.new()
	bulb.light_color = Color(0.78, 0.86, 1)
	bulb.light_energy = 1.15
	bulb.omni_range = 11.0
	bulb.position = Vector3(0.7, 3.45, 0)
	lamp.add_child(bulb)
	var spot := SpotLight3D.new()
	spot.light_color = Color(0.85, 0.9, 1)
	spot.light_energy = 1.4
	spot.spot_range = 14.0
	spot.spot_angle = 38.0
	spot.position = Vector3(0.7, 3.4, 0)
	spot.rotation_degrees = Vector3(-78, 0, 0)
	spot.shadow_enabled = false
	lamp.add_child(spot)