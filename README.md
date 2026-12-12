# SMART DOOR GUARD

A modular four-door automotive door-opening safety **simulation** built with Godot 4.8.

## Current prototype scope
- Four independently modeled doors: front-left, front-right, rear-left, rear-right.
- Simulated target classes are limited to **cars, motorcycles, and bicycles**.
- Per-door threat evaluation using target distance, closing direction, estimated time-to-arrival, and target class.
- Repeatable demonstration scenarios: normal traffic, traffic approach, high-speed approach, and simulated sensor fault.
- Bilingual English/Persian dashboard.
- Procedural 3D scene designed to run with Godot's Compatibility renderer.

## Important limitations
- All targets and sensor observations are simulated in software. There are no physical radar sensors, cameras, or vehicle data connections.
- Distance and time-to-arrival thresholds are demonstration values, not validated automotive safety limits.
- The prototype does not control real door locks or vehicle actuators. Door animation is visual only.
- The sensor-fault state is a diagnostic display in this simulation; it is not a validated fail-safe vehicle design.
- This project is not certified or suitable for use as a real vehicle safety system.

## Run on Windows 10
1. Install Godot 4.8 Standard.
2. Open Godot Project Manager and import this repository folder.
3. Open the project and run the main scene (F6) or project (F6/F5 as configured).

## Controls
- **Space:** demonstrate opening all four doors.
- **1:** normal traffic scenario.
- **2:** traffic approach scenario.
- **3:** high-speed approach scenario.
- **4:** simulated sensor fault.
- **R:** reset to normal traffic scenario.

## Android phone support
The project uses Godot 4's Compatibility renderer, which is the intended starting point for broader device support. An Android APK/AAB has **not** yet been exported or tested. Android export requires Godot 4.8 export templates and the Android build toolchain (Android SDK/JDK as required by that Godot version). Touch controls and mobile layout still need a dedicated pass before a phone build can be called ready.

## Project structure
- `scenes/` — application scenes.
- `scripts/` — simulation, vehicle, safety, and UI logic.
- `localization/` — translation resources.
- `docs/` — architecture and verification notes.

## Verification status
Source changes have been committed, but Godot 4.8 is not available in the editing environment. The project has not yet been imported, run, parsed, or tested in Godot after these changes. No runtime, visual, performance, or mobile-export success is claimed.
