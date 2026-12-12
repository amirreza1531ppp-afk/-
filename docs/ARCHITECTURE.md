# Architecture

## Runtime layers
1. **Presentation** — compact dark dashboard, camera, status visualization.
2. **Safety logic** — deterministic safety-state evaluation and door interlock.
3. **Simulation adapters** — vehicle motion, door actuator, scenario inputs.
4. **Extension boundary** — future real sensor and hardware adapters must implement validated interfaces and must never bypass the safety controller.

## Safety state model
- SAFE: no monitored threat; door request may be accepted.
- WARNING: approaching traffic; visual warning.
- DANGER: door opening inhibited.
- SENSOR FAULT: fail-safe interlock engaged.

The current thresholds are demonstration values only. They are not validated automotive thresholds and must be calibrated using vehicle-specific hazard analysis before any real-world use.

## Extension plan
- SensorAdapter: radar, camera, ultrasonic, simulated sensor.
- ScenarioProvider: repeatable scripted test cases.
- VehicleAdapter: kinematic vehicle, imported 3D vehicle, external simulator.
- Localization: English default and Persian translation resource.
- HardwareBridge: isolated interface for future bench hardware; no direct actuator control from UI.

## Design constraints
- UI never owns safety decisions.
- All door-open requests pass through the safety controller.
- Missing, stale, or invalid sensor data must resolve to a restrictive state.
- Simulation and hardware modes must be visibly distinguished.
