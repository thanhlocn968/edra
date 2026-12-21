# ELYNDRA — THE LAST ECLIPSE

A 2D side-scrolling Gothic dark-fantasy RPG built with Godot 4.8 Standard and GDScript.

## Current milestone

**Project Foundation (in progress)**
- Godot 4.8 project boot scene.
- Minimal playable Kael greybox with keyboard movement.
- Initial architecture and save-system boundary.
- Offline-first; no server or account dependency.

## Run

1. Open Godot 4.8 Standard.
2. Import this repository by selecting the `project.godot` file.
3. Press **F6** to run the current main scene, or **F5** after the main scene is configured.

Controls: **A/D** or **Left/Right** to move; **Space** to jump (Godot's default `ui_accept` action).

## Project structure

- `scenes/` — Godot scenes.
- `scripts/core/` — application state and save services.
- `scripts/player/` — player controller.
- `docs/` — architecture and development notes.
- `tests/` — future automated tests and test fixtures.

## Status and limitations

This is an early greybox foundation. Visuals are placeholders, combat, progression, inventory, offline farming, and final art are not implemented yet. Runtime validation must be performed in Godot 4.8; a GitHub commit alone is not proof that the project runs.
