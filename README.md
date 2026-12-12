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
The project uses Godot 4's Compatibility renderer. The dashboard now uses a scrollable, width-aware panel, larger touch targets, and a two-column scenario button layout. These are source-level mobile adaptations; they have **not** yet been run or visually verified on a phone.

### Build a test APK with Godot 4.8 on Windows
1. Download and open the **Godot 4.8 Standard** editor, then import this project.
2. In Godot, choose **Project > Install Android Build Template** if prompted, and install the matching 4.8 export templates through the template manager.
3. Choose **Project > Export**, add an **Android** preset, and follow the Android setup prompt. Godot 4.8 can guide the automatic Android/Java SDK setup through **Project > Setup Android Build...**.
4. In the Android preset, set a unique package identifier (for example, `org.example.smartdoorguard`) and use the debug export option for a personal test build.
5. Export as an **APK** for direct installation on a test phone. Transfer the APK to the phone and allow installation from that file source when Android asks.
6. Test only as a software simulation. Do not connect this prototype to a real vehicle.

For direct Android export, Godot 4.8's setup flow installs/configures the Android and Java tools. If configuring manually, the official Godot guide recommends OpenJDK 17 and the Android SDK, then setting both paths in Editor Settings.

**Status:** No APK/AAB has been generated or installed yet. A successful export and a real-device test are still required before calling the Android version ready.

## Project structure
- `scenes/` — application scenes.
- `scripts/` — simulation, vehicle, safety, and UI logic.
- `localization/` — translation resources.
- `docs/` — architecture and verification notes.

## Verification status
Source changes have been committed, but Godot 4.8 is not available in the editing environment. The project has not yet been imported, run, parsed, or tested in Godot after these changes. No runtime, visual, performance, or mobile-export success is claimed.
