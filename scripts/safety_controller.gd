extends Node
class_name SafetyController

signal state_changed(state: String, reason: String)

enum State { SAFE, WARNING, DANGER, SENSOR_FAULT }

const DOOR_NAMES := ["FRONT_LEFT", "FRONT_RIGHT", "REAR_LEFT", "REAR_RIGHT"]
const WARNING_TTC := 5.0
const DANGER_TTC := 2.5
const MAX_RELEVANT_DISTANCE_M := 22.0

var sensor_healthy: bool = true
var door_results: Dictionary = {}
var state: State = State.SAFE

func _ready() -> void:
	for door_name in DOOR_NAMES:
		door_results[door_name] = {"state": "SAFE", "reason": "No relevant approaching target.", "distance": -1.0, "closing_speed": 0.0, "ttc": -1.0, "target_type": "NONE"}

func evaluate_door(door_name: String, targets: Array, door_position: Vector3) -> Dictionary:
	if not sensor_healthy:
		var fault := _result("SENSOR FAULT", "Sensor data unavailable; automatic door inhibition is not authorized in this prototype.", -1.0, 0.0, -1.0, "UNKNOWN")
		door_results[door_name] = fault
		_update_global_state()
		return fault

	var best := _result("SAFE", "No relevant approaching target.", -1.0, 0.0, -1.0, "NONE")
	var best_severity := 0

	for target in targets:
		if not is_instance_valid(target) or not bool(target.get_meta("is_active", false)): 
			continue
		var target_type := str(target.get_meta("target_type", "UNKNOWN"))
		if not ["CAR", "MOTORCYCLE", "BICYCLE"].has(target_type):
			continue

		var target_position: Vector3 = target.global_position
		var relative: Vector3 = door_position - target_position
		var distance: float = relative.length()
		var velocity: Vector3 = target.get_meta("velocity", Vector3.ZERO)
		var speed_squared := velocity.length_squared()
		if distance > MAX_RELEVANT_DISTANCE_M or speed_squared < 0.01:
			continue

		# Closest-approach prediction: a target is relevant only when its
		# projected path intersects the approximate door-opening envelope.
		var ttc := relative.dot(velocity) / speed_squared
		if ttc < 0.0 or ttc > WARNING_TTC:
			continue
		var projected_position: Vector3 = target_position + velocity * ttc
		var miss_distance: float = projected_position.distance_to(door_position)
		const DOOR_ENVELOPE_RADIUS_M := 2.4
		if miss_distance > DOOR_ENVELOPE_RADIUS_M:
			continue

		var closing_speed := velocity.length()
		var candidate_state := "WARNING"
		var reason := "%s path may enter this door zone in %.1f s (miss distance %.1f m)." % [target_type, ttc, miss_distance]
		var severity := 1
		if ttc <= DANGER_TTC:
			candidate_state = "DANGER"
			reason = "%s path is predicted to intersect this door zone in %.1f s." % [target_type, ttc]
			severity = 2

		if severity > best_severity:
			best_severity = severity
			best = _result(candidate_state, reason, distance, closing_speed, ttc, target_type)

	door_results[door_name] = best
	_update_global_state()
	return best

func set_sensor_health(healthy: bool) -> void:
	sensor_healthy = healthy
	if not healthy:
		for door_name in DOOR_NAMES:
			door_results[door_name] = _result("SENSOR FAULT", "Sensor data unavailable. Prototype displays fault and does not control a real vehicle door.", -1.0, 0.0, -1.0, "UNKNOWN")
	_update_global_state()

func _result(status: String, reason: String, distance: float, speed: float, ttc: float, target_type: String) -> Dictionary:
	return {"state": status, "reason": reason, "distance": distance, "closing_speed": speed, "ttc": ttc, "target_type": target_type}

func _update_global_state() -> void:
	var next_state := State.SAFE
	for result in door_results.values():
		var status: String = result.state
		if status == "SENSOR FAULT":
			next_state = State.SENSOR_FAULT
			break
		elif status == "DANGER":
			next_state = State.DANGER
		elif status == "WARNING" and next_state == State.SAFE:
			next_state = State.WARNING
	if next_state != state:
		state = next_state
		state_changed.emit(state_name(), state_reason())

func state_name() -> String:
	match state:
		State.WARNING: return "WARNING"
		State.DANGER: return "DANGER"
		State.SENSOR_FAULT: return "SENSOR FAULT"
		_: return "SAFE"

func state_reason() -> String:
	for door_name in DOOR_NAMES:
		var result: Dictionary = door_results[door_name]
		if result.state != "SAFE":
			return "%s: %s" % [door_name.replace("_", " "), result.reason]
	return "No approaching car, motorcycle, or bicycle is predicted to enter a door zone."

func get_door_interlocked(_door_name: String) -> bool:
	# Simulation-only indication. No real vehicle lock or actuator is controlled.
	return false
