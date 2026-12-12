extends Node3D
class_name GuardVehicle

@export var body_color: Color = Color(0.12, 0.2, 0.29)
var door_pivots: Dictionary = {}
var door_angles: Dictionary = {}
var door_targets: Dictionary = {}

const DOOR_NAMES := ["FRONT_LEFT", "FRONT_RIGHT", "REAR_LEFT", "REAR_RIGHT"]

func _ready() -> void:
	_build_vehicle()

func _process(delta: float) -> void:
	for door_name in DOOR_NAMES:
		var pivot: Node3D = door_pivots[door_name]
		var angle: float = float(door_angles[door_name])
		var target: float = float(door_targets[door_name])
		angle = move_toward(angle, target, delta * 1.8)
		door_angles[door_name] = angle
		pivot.rotation.y = -angle if door_name.ends_with("LEFT") else angle

func request_door(door_name: String, open: bool, inhibited: bool = false) -> bool:
	if not door_pivots.has(door_name):
		return false
	if inhibited and open:
		return false
	door_targets[door_name] = deg_to_rad(58.0) if open else 0.0
	return true

func request_all_doors(open: bool, inhibited_doors: Dictionary = {}) -> void:
	for door_name in DOOR_NAMES:
		request_door(door_name, open, bool(inhibited_doors.get(door_name, false)))

func _build_vehicle() -> void:
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.05, 0.62, 4.35)
	body.mesh = body_mesh
	body.position.y = 0.78
	body.material_override = _material(body_color, 0.32, 0.48)
	add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.62, 0.62, 2.45)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.34, -0.05)
	cabin.material_override = _material(Color(0.035, 0.075, 0.105), 0.18, 0.25)
	add_child(cabin)

	for x in [-1.04, 1.04]:
		for z in [-1.42, 1.42]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.37
			wheel_mesh.bottom_radius = 0.37
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.43, z)
			wheel.material_override = _material(Color(0.012, 0.015, 0.02), 0.65, 0.3)
			add_child(wheel)

	_add_door("FRONT_LEFT", -1.02, -0.98, -1.0)
	_add_door("FRONT_RIGHT", 1.02, -0.98, 1.0)
	_add_door("REAR_LEFT", -1.02, 0.92, -1.0)
	_add_door("REAR_RIGHT", 1.02, 0.92, 1.0)

func _add_door(door_name: String, x: float, z: float, side: float) -> void:
	var pivot := Node3D.new()
	pivot.position = Vector3(x, 1.02, z)
	add_child(pivot)
	var door := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.08, 0.55, 1.28)
	door.mesh = mesh
	door.position = Vector3(side * 0.02, 0.0, 0.62)
	door.material_override = _material(body_color.lightened(0.12), 0.28, 0.42)
	pivot.add_child(door)
	door_pivots[door_name] = pivot
	door_angles[door_name] = 0.0
	door_targets[door_name] = 0.0

func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
