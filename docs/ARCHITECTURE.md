# Architecture

## Runtime layers
1. **Presentation** — 3D road scene, four-door vehicle model, target actors, and bilingual dashboard.
2. **Safety logic** — per-door threat evaluation and overall status aggregation.
3. **Simulation actors** — car, motorcycle, and bicycle targets with scripted motion.
4. **Extension boundary** — future real sensor adapters must provide validated target tracks and health diagnostics. They must not bypass a separately validated safety controller.

## Supported target classes
The current software simulation intentionally recognizes only:
- CAR
- MOTORCYCLE
- BICYCLE

Pedestrians and other object classes are outside the current prototype scope.

## Four-door model
Each door is evaluated independently:
- FRONT_LEFT
- FRONT_RIGHT
- REAR_LEFT
- REAR_RIGHT

For each door, the simulation compares target position and velocity against a representative door-zone point. It estimates closing speed along the target-to-door direction and computes a simple time-to-arrival estimate.

## Safety-state model
- SAFE: no simulated target currently meets the demonstration threat criteria.
- WARNING: a simulated target is estimated to reach the representative door point within the warning window.
- DANGER: a simulated target is estimated to reach the representative door point within the danger window.
- SENSOR FAULT: simulated sensor health is marked unavailable.

## Important engineering limitations
The current threat model is intentionally simplified. It does not yet model full swept door volumes, object dimensions, occlusion, multiple radar fields of view, uncertainty propagation, sensor fusion, braking/vehicle motion, or validated TTC thresholds. A distance-to-point estimate is not a substitute for collision prediction against the full door-opening envelope.

The sensor-fault display is diagnostic only. This prototype does not control actual door locks, latches, or vehicle actuators. It must not be used to make real-world door-opening decisions.

## Extension plan
- Replace representative points with full 3D swept-volume door envelopes.
- Add simulated sensor fields of view, detection confidence, latency, occlusion, and independent sensor faults.
- Add scenario playback and automated regression tests.
- Add a hardware abstraction layer that remains disconnected from vehicle actuators.
- Add Android touch UI and validate mobile performance before publishing an APK.

## Design constraints
- UI never owns safety decisions.
- All simulated door requests pass through the simulation controller.
- Missing, stale, or invalid sensor data must be visible as a fault state.
- Simulation and future hardware modes must be visibly distinguished.
- No hardware or real vehicle integration is permitted until a separate safety engineering and validation program is complete.
