# Development Roadmap

## Phase 1 — Project foundation
- Godot 4.8 project, 3D road blockout, two placeholder vehicles.
- Modular safety controller and door interlock.
- Compact dark bilingual dashboard and scenario shortcuts.

## Phase 2 — Visual quality
- Replace procedural blockout cars with licensed or original high-quality vehicle assets.
- Add PBR paint, glass, wheels, headlamps, realistic road materials, environment props, shadows, and camera tuning.
- Add detailed driver door hinge, latch, and animation.

## Phase 3 — Simulation fidelity
- Time-to-collision calculation from relative speed and distance.
- Sensor fields of view, detection confidence, latency, occlusion, and sensor faults.
- Scenarios for cars, motorcycles, bicycles, rain, night, and sudden door opening.
- Automated repeatable tests and exportable reports.

## Phase 4 — Engineering delivery
- Hardware abstraction layer and simulated hardware bridge.
- Configuration profiles, localization packs, diagnostics, and versioned scenario modules.
- Performance profiling on low- and high-spec PCs.
- Windows export and reproducible release packaging.

## Verification status
The initial source scaffold has been committed to GitHub. It has not yet been imported or run in Godot 4.8 in this environment, so no runtime, visual, or performance test is claimed.
