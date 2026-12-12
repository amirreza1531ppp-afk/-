extends Node3D

const VehicleScript = preload("res://scripts/vehicle.gd")
const SafetyScript = preload("res://scripts/safety_controller.gd")
const DashboardScript = preload("res://scripts/dashboard.gd")

var safety: Node
var ego_vehicle: Node3D
var approaching_vehicle: Node3D
var dashboard: CanvasLayer
var door_open := false
var active_scenario := 1

func _ready() -> void:
    _build_environment()
    _build_road()
    _build_vehicles()
    safety = SafetyScript.new()
    add_child(safety)
    dashboard = DashboardScript.new()
    add_child(dashboard)
    dashboard.setup(safety)
    safety.state_changed.connect(dashboard.refresh)
    dashboard.door_request.connect(_on_door_request)
    dashboard.scenario_requested.connect(_on_scenario_requested)
    _on_scenario_requested(1)

func _process(_delta: float) -> void:
    if not is_instance_valid(approaching_vehicle):
        return
    # The approaching vehicle moves continuously without user input.
    var distance := absf(approaching_vehicle.global_position.z - ego_vehicle.global_position.z)
    safety.distance_m = maxf(distance, 0.5)
    safety.closing_speed_kph = approaching_vehicle.approach_speed * 3.6
    safety.evaluate()
    dashboard.set_live_values(safety.distance_m, safety.closing_speed_kph)
    # Recycle the traffic actor so the demo keeps running indefinitely.
    if approaching_vehicle.global_position.z > 5.0:
        approaching_vehicle.position.z = -42.0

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
    camera.position = Vector3(10.5, 9.0, 15.5)
    camera.look_at(Vector3(0, 0.2, -3.0), Vector3.UP)
    camera.fov = 52.0
    add_child(camera)
    camera.current = true

func _build_road() -> void:
    var road := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(10.5, 0.12, 90.0)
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

func _build_vehicles() -> void:
    ego_vehicle = VehicleScript.new()
    ego_vehicle.body_color = Color(0.62, 0.67, 0.72)
    ego_vehicle.position = Vector3(-2.2, 0, 2.0)
    add_child(ego_vehicle)

    approaching_vehicle = VehicleScript.new()
    approaching_vehicle.body_color = Color(0.16, 0.29, 0.43)
    approaching_vehicle.is_approaching = true
    approaching_vehicle.approach_speed = 2.0
    approaching_vehicle.position = Vector3(2.1, 0, -42.0)
    add_child(approaching_vehicle)

func _on_door_request(open: bool) -> void:
    var allowed: bool = ego_vehicle.request_door(open, safety.door_interlocked)
    if allowed:
        door_open = open
        dashboard.set_door_status("OPEN" if open else "CLOSED")
    else:
        dashboard.set_door_status("INTERLOCKED")

func _on_scenario_requested(scenario: int) -> void:
    active_scenario = scenario
    safety.sensor_healthy = true
    match scenario:
        1: # Slow traffic approaches from far away; state changes live.
            approaching_vehicle.position.z = -42.0
            approaching_vehicle.approach_speed = 2.0
        2: # Faster traffic: warning then danger as it closes in.
            approaching_vehicle.position.z = -20.0
            approaching_vehicle.approach_speed = 3.6
        3: # High-speed close approach.
            approaching_vehicle.position.z = -10.0
            approaching_vehicle.approach_speed = 7.0
        4: # Sensor fault: restrictive fail-safe while traffic continues.
            approaching_vehicle.position.z = -20.0
            approaching_vehicle.approach_speed = 3.6
            safety.sensor_healthy = false
    safety.distance_m = absf(approaching_vehicle.position.z - ego_vehicle.position.z)
    safety.closing_speed_kph = approaching_vehicle.approach_speed * 3.6
    safety.evaluate()
    dashboard.refresh(safety.state_name(), safety.state_reason())

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = roughness
    return material
