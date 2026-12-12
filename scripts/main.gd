extends Node3D

const VehicleScript = preload("res://scripts/vehicle.gd")
const SafetyScript = preload("res://scripts/safety_controller.gd")
const DashboardScript = preload("res://scripts/dashboard.gd")

const DOOR_NAMES := ["FRONT_LEFT", "FRONT_RIGHT", "REAR_LEFT", "REAR_RIGHT"]

var safety: Node
var ego_vehicle: Node3D
var dashboard: CanvasLayer
var targets: Array[Node3D] = []
var target_root: Node3D
var door_open := false
var active_scenario := 1
var scenario_time := 0.0

func _ready() -> void:
	_build_environment()
	_build_road()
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
	scenario_time += delta
	for target in targets:
		if not is_instance_valid(target):
			continue
		target.global_position += target.get_meta("velocity") * delta
		if target.global_position.z > 28.0:
			target.global_position.z = -28.0
		elif target.global_position.z < -28.0:
			target.global_position.z = 28.0

	var summary := {}
	for door_name in DOOR_NAMES:
		var door_position: Vector3 = ego_vehicle.global_position + _door_sensor_position(door_name)
		var result: Dictionary = safety.evaluate_door(door_name, targets, door_position)
		summary[door_name] = result.state
	dashboard.set_door_status(_door_summary(summary))
	var primary: Dictionary = _most_urgent_result()
	dashboard.set_live_values(float(primary.distance), float(primary.closing_speed) * 3.6, float(primary.ttc))
	dashboard.set_target_summary(_target_counts())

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
	environment.ambient_light_color = Color(0.42, 0.49, 0.6)
	environment.ambient_light_energy = 0.55
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	var camera := Camera3D.new()
	camera.position = Vector3(11.5, 10.5, 16.5)
	camera.look_at(Vector3(0, 0.3, -2.0), Vector3.UP)
	camera.fov = 52.0
	add_child(camera)
	camera.current = true

func _build_road() -> void:
	var road := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(13.0, 0.12, 90.0)
	road.mesh = mesh
	road.position = Vector3(0, -0.12, -15.0)
	road.material_override = _mat(Color(0.075, 0.09, 0.11), 0.0, 0.95)
	add_child(road)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(90, 100)
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.2, -15)
	ground.material_override = _mat(Color(0.12, 0.16, 0.15), 0.0, 1.0)
	add_child(ground)

	for z in range(-55, 30, 7):
		var stripe := MeshInstance3D.new()
		var stripe_mesh := BoxMesh.new()
		stripe_mesh.size = Vector3(0.12, 0.025, 3.2)
		stripe.mesh = stripe_mesh
		stripe.position = Vector3(0, -0.045, z)
		stripe.material_override = _mat(Color(0.72, 0.76, 0.78), 0.0, 0.8)
		add_child(stripe)

func _build_vehicle() -> void:
	ego_vehicle = VehicleScript.new()
	ego_vehicle.body_color = Color(0.62, 0.67, 0.72)
	ego_vehicle.position = Vector3(0, 0, 2.0)
	add_child(ego_vehicle)

func _build_targets() -> void:
	target_root = Node3D.new()
	add_child(target_root)
	_add_target("CAR", Vector3(-4.2, 0, -20), Vector3(0, 0, 5.0), Color(0.12, 0.3, 0.55))
	_add_target("MOTORCYCLE", Vector3(4.0, 0, 18), Vector3(0, 0, -7.0), Color(0.9, 0.42, 0.12))
	_add_target("BICYCLE", Vector3(-3.7, 0, 22), Vector3(0, 0, -3.2), Color(0.18, 0.65, 0.38))

func _add_target(kind: String, at: Vector3, velocity: Vector3, tint: Color) -> void:
	var actor := Node3D.new()
	actor.set_meta("target_type", kind)
	actor.set_meta("velocity", velocity)
	actor.set_meta("is_active", true)
	actor.set_script(null)
	actor.set_meta("class_name", kind)
	actor.position = at
	actor.set_meta("speed", velocity.length())
	actor.set_meta("target_type", kind)
	actor.set_meta("velocity", velocity)
	actor.set_meta("is_active", true)
	actor.set_meta("kind", kind)
	actor.set_meta("tint", tint)
	# Dynamic properties are supplied through metadata by lightweight accessors below.
	actor.add_to_group("simulated_targets")
	var visual := MeshInstance3D.new()
	if kind == "CAR":
		var shape := BoxMesh.new()
		shape.size = Vector3(1.75, 0.85, 3.7)
		visual.mesh = shape
	elif kind == "MOTORCYCLE":
		var shape := BoxMesh.new()
		shape.size = Vector3(0.55, 0.8, 1.8)
		visual.mesh = shape
	else:
		var shape := BoxMesh.new()
		shape.size = Vector3(0.35, 0.8, 1.45)
		visual.mesh = shape
	visual.position.y = 0.55
	visual.material_override = _mat(tint, 0.18, 0.5)
	actor.add_child(visual)
	target_root.add_child(actor)
	# Use a small script-like property bridge via a child metadata convention.
	actor.set_meta("target_type", kind)
	actor.set_meta("velocity", velocity)
	actor.set_meta("is_active", true)
	targets.append(actor)

func _door_sensor_position(door_name: String) -> Vector3:
	match door_name:
		"FRONT_LEFT": return Vector3(-1.25, 0.8, 0.95)
		"FRONT_RIGHT": return Vector3(1.25, 0.8, 0.95)
		"REAR_LEFT": return Vector3(-1.25, 0.8, -1.05)
		_: return Vector3(1.25, 0.8, -1.05)

func _on_door_request(open: bool) -> void:
	door_open = open
	# Prototype animates all doors only as a visual demonstration.
	# It does not connect to, or control, a real vehicle locking system.
	ego_vehicle.request_all_doors(open)
	dashboard.set_door_status("OPEN" if open else "CLOSED")

func _on_scenario_requested(scenario: int) -> void:
	active_scenario = scenario
	for target in targets:
		target.set_meta("is_active", scenario != 4)
		match str(target.get_meta("target_type")):
			"CAR":
				target.position = Vector3(-4.2, 0, -20.0 if scenario == 2 else -12.0 if scenario == 3 else -24.0)
				target.set_meta("velocity", Vector3(0, 0, 5.0 if scenario == 1 else 7.0 if scenario == 2 else 11.0))
			"MOTORCYCLE":
				target.position = Vector3(4.0, 0, 18.0)
				target.set_meta("velocity", Vector3(0, 0, -7.0 if scenario != 3 else -12.0))
			"BICYCLE":
				target.position = Vector3(-3.7, 0, 22.0)
				target.set_meta("velocity", Vector3(0, 0, -3.2 if scenario != 3 else -5.0))
	safety.set_sensor_health(scenario != 4)
	if scenario == 4:
		for door_name in DOOR_NAMES:
			safety.evaluate_door(door_name, [], Vector3.ZERO)
	dashboard.refresh(safety.state_name(), safety.state_reason())

func _most_urgent_result() -> Dictionary:
	var selected: Dictionary = {"distance": -1.0, "closing_speed": 0.0, "ttc": -1.0, "state": "SAFE"}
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

func _target_counts() -> String:
	var counts := {"CAR": 0, "MOTORCYCLE": 0, "BICYCLE": 0}
	for target in targets:
		if bool(target.get_meta("is_active")):
			var kind := str(target.get_meta("target_type"))
			counts[kind] += 1
	return "CAR %d   MOTORCYCLE %d   BICYCLE %d" % [counts.CAR, counts.MOTORCYCLE, counts.BICYCLE]

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
