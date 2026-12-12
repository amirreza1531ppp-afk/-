extends Node3D
class_name GuardVehicle

@export var body_color: Color = Color(0.12, 0.2, 0.29)
const MODEL_PATH := "res://assets/2020_mercedes-benz_g-class_amg_g_63.glb"
var door_pivots: Dictionary = {}
var door_angles: Dictionary = {}
var door_targets: Dictionary = {}

func _ready() -> void:
	_build_vehicle()

func _process(delta: float) -> void:
	for door_name in door_pivots:
		var pivot: Node3D = door_pivots[door_name]
		var angle := move_toward(float(door_angles[door_name]), float(door_targets[door_name]), delta * 1.8)
		door_angles[door_name] = angle
		pivot.rotation.y = angle

func request_door(door_name: String, open: bool, inhibited: bool = false) -> bool:
	if not door_pivots.has(door_name) or (inhibited and open):
		return false
	door_targets[door_name] = deg_to_rad(62.0) if open else 0.0
	return true

func request_roadside_door(open: bool) -> void:
	request_door("ROAD_SIDE_FRONT", open)

func _build_vehicle() -> void:
	if ResourceLoader.exists(MODEL_PATH):
		var packed := load(MODEL_PATH) as PackedScene
		if packed:
			var model := packed.instantiate() as Node3D
			if model:
				model.name = "MercedesG63Model"
				model.scale = Vector3.ONE * 100.0
				add_child(model)
	else:
		_build_fallback_body()

	# Separate hinged panel used as a visual door demonstration.
	var pivot := Node3D.new()
	pivot.name = "RoadSideDoorHinge"
	pivot.position = Vector3(1.05, 0.95, 0.25)
	add_child(pivot)
	var panel := MeshInstance3D.new()
	panel.name = "RoadSideDoorPanel"
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.10, 0.88, 1.12)
	panel.mesh = panel_mesh
	panel.position = Vector3(0.05, 0.0, 0.56)
	panel.material_override = _material(Color(0.12, 0.17, 0.22), 0.48, 0.3)
	pivot.add_child(panel)
	var glass := MeshInstance3D.new()
	var glass_mesh := BoxMesh.new()
	glass_mesh.size = Vector3(0.055, 0.36, 0.88)
	glass.mesh = glass_mesh
	glass.position = Vector3(0.055, 0.23, 0.56)
	glass.material_override = _material(Color(0.025, 0.07, 0.095), 0.25, 0.16)
	pivot.add_child(glass)
	door_pivots["ROAD_SIDE_FRONT"] = pivot
	door_angles["ROAD_SIDE_FRONT"] = 0.0
	door_targets["ROAD_SIDE_FRONT"] = 0.0

func _build_fallback_body() -> void:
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

func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
