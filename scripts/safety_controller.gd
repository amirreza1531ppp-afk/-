extends Node
class_name SafetyController

signal state_changed(state: String, reason: String)

enum State { SAFE, WARNING, DANGER, SENSOR_FAULT }

var state: State = State.SAFE
var distance_m: float = 28.0
var closing_speed_kph: float = 24.0
var sensor_healthy: bool = true
var door_interlocked: bool = false

func evaluate() -> void:
	var previous := state
	if not sensor_healthy:
		state = State.SENSOR_FAULT
	elif distance_m <= 7.0 and closing_speed_kph >= 8.0:
		state = State.DANGER
	elif distance_m <= 18.0 and closing_speed_kph >= 4.0:
		state = State.WARNING
	else:
		state = State.SAFE

	door_interlocked = state == State.DANGER or state == State.SENSOR_FAULT
	if state != previous:
		state_changed.emit(state_name(), state_reason())

func set_scenario(scenario: int) -> void:
	match scenario:
		1: # Safe
			sensor_healthy = true
			distance_m = 32.0
			closing_speed_kph = 18.0
		2: # Warning
			sensor_healthy = true
			distance_m = 14.0
			closing_speed_kph = 22.0
		3: # Danger
			sensor_healthy = true
			distance_m = 4.5
			closing_speed_kph = 38.0
		4: # Sensor fault
			sensor_healthy = false
			distance_m = 0.0
			closing_speed_kph = 0.0
	evaluate()

func state_name() -> String:
	match state:
		State.SAFE: return "SAFE"
		State.WARNING: return "WARNING"
		State.DANGER: return "DANGER"
		_: return "SENSOR FAULT"

func state_reason() -> String:
	match state:
		State.SAFE: return "No approaching traffic in the monitored zone."
		State.WARNING: return "Approaching traffic detected. Driver alert active."
		State.DANGER: return "Collision risk detected. Door opening inhibited."
		_: return "Sensor data unavailable. Fail-safe interlock engaged."
