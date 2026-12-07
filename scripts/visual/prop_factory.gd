extends RefCounted
class_name PropFactory

const MAT_WET := preload("res://materials/asphalt_wet.tres")
const MAT_BUILD := preload("res://materials/building_facade.tres")
const MAT_WINDOW := preload("res://materials/window_glow.tres")
const MAT_CAR := preload("res://materials/car_wreck.tres")
const MAT_HEAD := preload("res://materials/headlight_glow.tres")
const MAT_POLE := preload("res://materials/metal_dark.tres")


static func make_wrecked_car(lights_on: bool) -> StaticBody3D:
	var root := StaticBody3D.new()
	root.collision_layer = 4
	root.add_to_group("car_roof")
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.1, 0.45, 1.05)
	body.mesh = bm
	var paint := StandardMaterial3D.new()
	var paints: Array[Color] = [Color(0.45, 0.16, 0.14), Color(0.18, 0.28, 0.42), Color(0.55, 0.52, 0.48), Color(0.22, 0.24, 0.2)]
	paint.albedo_color = paints[randi() % paints.size()]
	paint.metallic = 0.35
	paint.roughness = 0.45
	body.material_override = paint
	body.position.y = 0.28
	root.add_child(body)
	var cabin := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(1.15, 0.42, 0.92)
	cabin.mesh = cm
	cabin.material_override = MAT_CAR
	cabin.position = Vector3(-0.15, 0.62, 0)
	root.add_child(cabin)
	var hood := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.65, 0.2, 0.9)
	hood.mesh = hm
	hood.material_override = MAT_CAR
	hood.position = Vector3(0.72, 0.52, 0)
	hood.rotation_degrees.y = 8
	root.add_child(hood)
	for sx in [-0.75, 0.85]:
		for sz in [-0.42, 0.42]:
			var wheel := MeshInstance3D.new()
			var wm := CylinderMesh.new()
			wm.height = 0.14
			wm.top_radius = 0.2
			wm.bottom_radius = 0.2
			wheel.mesh = wm
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(sx, 0.14, sz)
			var tyre := StandardMaterial3D.new()
			tyre.albedo_color = Color(0.08, 0.08, 0.09)
			wheel.material_override = tyre
			root.add_child(wheel)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 0.9, 1.1)
	cs.shape = shape
	cs.position.y = 0.45
	root.add_child(cs)
	if lights_on:
		for side in [-1.0, 1.0]:
			var hl := MeshInstance3D.new()
			var hl_m := BoxMesh.new()
			hl_m.size = Vector3(0.12, 0.1, 0.14)
			hl.mesh = hl_m
			hl.material_override = MAT_HEAD
			hl.position = Vector3(side * 1.05, 0.38, 0.38)
			root.add_child(hl)
		var pl := OmniLight3D.new()
		pl.light_color = Color(1, 0.8, 0.5)
		pl.light_energy = 0.4
		pl.omni_range = 5.5
		pl.position = Vector3(0.9, 0.35, 0.35)
		root.add_child(pl)
	return root


static func make_street_lamp() -> Node3D:
	var root := Node3D.new()
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.height = 3.8
	pm.top_radius = 0.055
	pm.bottom_radius = 0.07
	pole.mesh = pm
	pole.material_override = MAT_POLE
	pole.position.y = 1.9
	root.add_child(pole)
	var arm := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(0.75, 0.06, 0.06)
	arm.mesh = am
	arm.material_override = MAT_POLE
	arm.position = Vector3(0.35, 3.75, 0)
	root.add_child(arm)
	var fixture := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(0.35, 0.12, 0.22)
	fixture.mesh = fm
	fixture.material_override = MAT_POLE
	fixture.position = Vector3(0.68, 3.68, 0)
	root.add_child(fixture)
	var bulb := OmniLight3D.new()
	bulb.light_color = Color(0.82, 0.9, 1)
	bulb.light_energy = 1.25
	bulb.omni_range = 12.0
	bulb.position = Vector3(0.68, 3.55, 0)
	root.add_child(bulb)
	var spot := SpotLight3D.new()
	spot.light_color = Color(0.9, 0.94, 1)
	spot.light_energy = 2.0
	spot.spot_range = 14.0
	spot.spot_angle = 42.0
	spot.shadow_enabled = false
	spot.position = Vector3(0.68, 3.5, 0)
	spot.rotation_degrees = Vector3(-72, 0, 0)
	root.add_child(spot)
	return root


static func make_building_facade(width: float, height: float) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 4
	var mesh_i := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, height, 1.2)
	mesh_i.mesh = mesh
	mesh_i.material_override = MAT_BUILD
	mesh_i.position = Vector3(0, height * 0.5, 0)
	b.add_child(mesh_i)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, height, 1.2)
	col.shape = shape
	col.position = Vector3(0, height * 0.5, 0)
	b.add_child(col)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for row in 4:
		for col_i in int(width / 1.2):
			if rng.randf() < 0.3:
				continue
			var w := MeshInstance3D.new()
			var wm := BoxMesh.new()
			wm.size = Vector3(0.65, 0.75, 0.1)
			w.mesh = wm
			w.material_override = MAT_WINDOW if rng.randf() > 0.3 else MAT_BUILD
			w.position = Vector3(-width * 0.5 + 0.85 + col_i * 1.15, 0.85 + row * 1.35, 0.62)
			b.add_child(w)
	return b