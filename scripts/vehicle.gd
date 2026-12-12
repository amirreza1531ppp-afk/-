extends Node3D
class_name GuardVehicle

@export var body_color: Color = Color(0.12, 0.2, 0.29)
@export var is_approaching: bool = false
@export var approach_speed: float = 2.5
var door_pivot: Node3D
var door_angle: float = 0.0
var door_target: float = 0.0

func _ready() -> void:
	_build_vehicle()

func _process(delta: float) -> void:
	if is_approaching:
		position.z += approach_speed * delta
	if door_pivot:
		door_angle = move_toward(door_angle, door_target, delta * 1.8)
		door_pivot.rotation.y = -door_angle

func request_door(open: bool, inhibited: bool = false) -> bool:
	if inhibited and open:
		return false
	door_target = deg_to_rad(58.0) if open else 0.0
	return true

func _build_vehicle() -> void:
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.62, 4.2)
	body.mesh = body_mesh
	body.position.y = 0.78
	body.material_override = _material(body_color, 0.28, 0.72)
	add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.58, 0.58, 2.05)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.32, -0.12)
	cabin.material_override = _material(Color(0.035, 0.07, 0.095), 0.12, 0.88)
	add_child(cabin)

	for x in [-1.02, 1.02]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.43, z)
			wheel.material_override = _material(Color(0.012, 0.015, 0.02), 0.9, 0.2)
			add_child(wheel)

	door_pivot = Node3D.new()
	door_pivot.position = Vector3(-1.0, 1.02, -0.25)
	add_child(door_pivot)
	var door := MeshInstance3D.new()
	var door_mesh := BoxMesh.new()
	door_mesh.size = Vector3(0.08, 0.54, 1.35)
	door.mesh = door_mesh
	door.position = Vector3(-0.02, 0.0, 0.58)
	door.material_override = _material(body_color.lightened(0.12), 0.24, 0.7)
	door_pivot.add_child(door)

func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
