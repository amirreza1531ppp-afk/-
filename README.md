# SMART DOOR GUARD

A modular automotive door-opening safety simulation built with **Godot 4.8**.

## Product direction
- Premium, restrained dark engineering interface.
- English as the default UI language, with localization-ready architecture.
- A wide camera composition showing both vehicles and the road.
- Compact telemetry panel: distance, closing speed, time-to-collision (TTC), sensor state, and door interlock.
- Green / amber / red safety states and a fail-safe response to sensor faults.
- Extensible scenario, sensor, vehicle, and hardware-adapter architecture.

## Safety behavior in this prototype
- **SAFE:** door opening permitted.
- **WARNING:** driver receives a warning.
- **DANGER:** door opening is inhibited.
- **SENSOR FAULT:** fail-safe interlock is engaged.

This is a software simulation, not a certified automotive safety system. Real-vehicle integration requires validated hardware, safety engineering, and formal testing.

## Run
Open this folder in Godot 4.8 and press **F6** on `scenes/main.tscn`, or import the project through Godot Project Manager.

## Controls
- **Space:** request door open / close.
- The traffic vehicle moves automatically; distance, closing speed, TTC, and safety state update live.
- **1:** safe scenario.
- **2:** warning scenario.
- **3:** danger scenario.
- **4:** sensor fault scenario.
- **R:** reset simulation.

## Project structure
- `scenes/` — application scenes.
- `scripts/` — simulation, vehicle, safety, and UI logic.
- `localization/` — translation resources.
- `docs/` — architecture and verification notes.
