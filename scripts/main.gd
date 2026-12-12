extends Node3D

const VehicleScript = preload("res://scripts/vehicle.gd")
const SafetyScript = preload("res://scripts/safety_controller.gd")
const DashboardScript = preload("res://scripts/dashboard.gd")
const MODEL_PATH := "res://assets/2020_mercedes-benz_g-class_amg_g_63.glb"
const DOOR_NAMES := ["FRONT_LEFT", "FRONT_RIGHT", "REAR_LEFT", "REAR_RIGHT"]

var safety: Node
var ego_vehicle: Node3D
var dashboard: CanvasLayer
var targets: Array[Node3D] = []
var target_root: Node3D
var door_open := false

func _ready() -> void:
	_build_environment()
	_build_road()
	_build_city_details()
	_build_vehicle()
	_build_targets()
	safety = SafetyScript.new()
	add_child(safety)
	dashboard = DashboardScript.new()
	add_child(dashboard)
	dashboard.setup(safety)
	safety.state_changed.connect(dashboard.refresh)
	dashboard.door_request.connect(_on_door_request)
	dashboard.scenario_requested.connect(_on_scenario_requested)
	_on_scenario_requested(1)

func _process(delta: float) -> void:
	for target in targets:
		if not is_instance_valid(target):
			continue
		target.global_position += target.get_meta("velocity") * delta
		if target.global_position.z > 32.0:
			target.global_position.z = -32.0
		elif target.global_position.z < -32.0:
			target.global_position.z = 32.0
	var states := {}
	for door_name in DOOR_NAMES:
		var result: Dictionary = safety.evaluate_door(door_name, targets, ego_vehicle.global_position + _door_sensor_position(door_name))
		states[door_name] = result.state
	dashboard.set_door_status(_door_summary(states))
	var primary := _most_urgent_result()
	dashboard.set_live_values(float(primary.distance), float(primary.closing_speed) * 3.6, float(primary.ttc))
	dashboard.set_target_summary("ONE PASSING CAR")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: _on_door_request(not door_open)
			KEY_1: _on_scenario_requested(1)
			KEY_2: _on_scenario_requested(2)
			KEY_3: _on_scenario_requested(3)
			KEY_4: _on_scenario_requested(4)
			KEY_R: _on_scenario_requested(1)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.61, 0.72)
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	var camera := Camera3D.new()
	camera.position = Vector3(12.5, 9.0, 15.0)
	camera.look_at(Vector3(-1.6, 0.7, -3.0), Vector3.UP)
	camera.fov = 48.0
	add_child(camera)
	camera.current = true

func _build_road() -> void:
	_add_box("Asphalt", Vector3(0, -0.12, -14), Vector3(16, 0.18, 100), Color(0.055, 0.065, 0.075), 0.0, 0.96)
	_add_box("RoadsidePavement", Vector3(-8.9, -0.02, -14), Vector3(2.0, 0.28, 100), Color(0.34, 0.35, 0.34), 0.0, 0.9)
	_add_box("FarPavement", Vector3(8.9, -0.02, -14), Vector3(2.0, 0.28, 100), Color(0.34, 0.35, 0.34), 0.0, 0.9)
	_add_box("CityGround", Vector3(0, -0.28, -14), Vector3(90, 0.12, 110), Color(0.16, 0.19, 0.18), 0.0, 1.0)
	for z in range(-60, 35, 7):
		_add_box("LaneDash", Vector3(1.0, -0.015, z), Vector3(0.12, 0.025, 3.1), Color(0.82, 0.79, 0.68), 0.0, 0.75)
	for z in range(-60, 35, 12):
		_add_box("CurbMark", Vector3(-7.82, 0.13, z), Vector3(0.12, 0.12, 5.0), Color(0.72, 0.72, 0.68), 0.0, 0.8)

func _build_city_details() -> void:
	var building_colors := [Color(0.31,0.34,0.37), Color(0.42,0.40,0.36), Color(0.25,0.30,0.34), Color(0.48,0.46,0.41)]
	for side in [-1.0, 1.0]:
		for i in range(7):
			var z := -48.0 + float(i) * 15.0
			var height := 8.0 + float((i * 7) % 5) * 1.8
			var x := side * 14.0
			_add_box("UrbanBuilding_%s_%s" % [side, i], Vector3(x, height * 0.5 - 0.1, z), Vector3(9.0, height, 12.0), building_colors[i % building_colors.size()], 0.05, 0.82)
			for floor_index in range(1, int(height / 2.4)):
				for window_index in range(3):
					var wx := x - side * 3.0 + float(window_index) * 2.7
					_add_box("Window", Vector3(wx, float(floor_index) * 2.4 + 1.0, z - 6.08), Vector3(1.45, 1.15, 0.06), Color(0.10,0.20,0.27), 0.25, 0.22)
	# Street lamps and planted trees on the pavement.
	for z in range(-48, 30, 16):
		var pole_x := -7.5
		_add_box("LampPost", Vector3(pole_x, 3.0, z), Vector3(0.12, 6.0, 0.12), Color(0.12,0.14,0.16), 0.72, 0.34)
		_add_box("LampArm", Vector3(pole_x + 0.65, 5.8, z), Vector3(1.3, 0.10, 0.10), Color(0.12,0.14,0.16), 0.72, 0.34)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(pole_x + 1.2, 5.55, z)
		lamp.light_color = Color(1.0, 0.82, 0.62)
		lamp.light_energy = 0.35
		lamp.omni_range = 7.0
		add_child(lamp)
		_add_box("TreeTrunk", Vector3(-9.0, 1.0, z + 4.0), Vector3(0.35, 2.0, 0.35), Color(0.22,0.15,0.10), 0.0, 1.0)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.25
		crown_mesh.height = 2.5
		crown.mesh = crown_mesh
		crown.position = Vector3(-9.0, 2.7, z + 4.0)
		crown.material_override = _mat(Color(0.12,0.25,0.16), 0.0, 0.9)
		add_child(crown)

func _build_vehicle() -> void:
	ego_vehicle = VehicleScript.new()
	ego_vehicle.position = Vector3(-4.65, 0.0, 2.0)
	add_child(ego_vehicle)

func _build_targets() -> void:
	target_root = Node3D.new()
	add_child(target_root)
	_add_target_car(Vector3(0.75, 0.0, -26.0))

func _add_target_car(at: Vector3) -> void:
	var actor := Node3D.new()
	actor.name = "PassingG63"
	actor.position = at
	actor.set_meta("target_type", "CAR")
	actor.set_meta("velocity", Vector3(0, 0, 5.2))
	actor.set_meta("is_active", true)
	if ResourceLoader.exists(MODEL_PATH):
		var packed := load(MODEL_PATH) as PackedScene
		if packed:
			var model := packed.instantiate() as Node3D
			if model:
				model.scale = Vector3.ONE * 100.0
				actor.add_child(model)
	else:
		var fallback := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(2.0, 1.3, 4.6)
		fallback.mesh = box
		fallback.position.y = 0.75
		fallback.material_override = _mat(Color(0.18,0.28,0.38), 0.5, 0.28)
		actor.add_child(fallback)
	target_root.add_child(actor)
	targets.append(actor)

func _door_sensor_position(door_name: String) -> Vector3:
	match door_name:
		"FRONT_RIGHT": return Vector3(1.35, 0.85, 0.9)
		"REAR_RIGHT": return Vector3(1.35, 0.85, -1.0)
		"FRONT_LEFT": return Vector3(-1.2, 0.85, 0.9)
		_: return Vector3(-1.2, 0.85, -1.0)

func _on_door_request(open: bool) -> void:
	door_open = open
	ego_vehicle.request_roadside_door(open)
	dashboard.set_door_status("STREET SIDE OPEN" if open else "CLOSED")

func _on_scenario_requested(scenario: int) -> void:
	var car: Node3D = targets[0]
	car.set_meta("is_active", scenario != 4)
	match scenario:
		1:
			car.position = Vector3(0.75, 0, -26.0)
			car.set_meta("velocity", Vector3(0,0,5.2))
		2:
			car.position = Vector3(0.75, 0, -17.0)
			car.set_meta("velocity", Vector3(0,0,7.0))
		3:
			car.position = Vector3(0.75, 0, -13.0)
			car.set_meta("velocity", Vector3(0,0,10.5))
		4:
			car.position = Vector3(0.75, 0, -26.0)
			car.set_meta("velocity", Vector3.ZERO)
	safety.set_sensor_health(scenario != 4)
	dashboard.refresh(safety.state_name(), safety.state_reason())

func _most_urgent_result() -> Dictionary:
	var selected := {"distance": -1.0, "closing_speed": 0.0, "ttc": -1.0, "state": "SAFE"}
	var rank := 0
	for result in safety.door_results.values():
		var current_rank := 2 if result.state == "DANGER" else 1 if result.state == "WARNING" else 0
		if current_rank > rank:
			rank = current_rank
			selected = result
	return selected

func _door_summary(states: Dictionary) -> String:
	var parts: Array[String] = []
	for door_name in DOOR_NAMES:
		parts.append("%s %s" % [door_name.replace("_", " "), states[door_name]])
	return " | ".join(parts)

func _add_box(node_name: String, at: Vector3, dimensions: Vector3, color: Color, metallic: float, roughness: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = at
	mesh_instance.material_override = _mat(color, metallic, roughness)
	add_child(mesh_instance)

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
