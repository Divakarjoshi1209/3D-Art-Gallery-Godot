# 3D Art Gallery

A first-person virtual art gallery built with Godot and GDScript. Explore the gallery, inspect artworks and sculptures, and adjust settings during the walkthrough.

## Features

- First-person movement and mouse look
- Interactive artwork and sculpture information panels
- Gallery guide and HUD interaction prompts
- Main menu, pause menu and settings
- Procedural gallery decoration and painting textures

## Getting started

1. Install Godot 4.7 (the project is configured for Forward Plus).
2. Clone this repository.
3. In Godot, choose **Import** and select the repository's `project.godot`.
4. Open the project and press **F5** to start from the main menu.

## Controls

| Action | Input |
| --- | --- |
| Move | W A S D |
| Look | Mouse |
| Sprint | Shift |
| Jump | Space |
| Inspect artwork | E |
| Pause / return | Esc |

## Project structure

- `assets/materials/` — reusable gallery materials
- `scenes/` — gallery, artwork, player and menu scenes
- `scripts/` — gallery logic, artwork, player and UI behavior
- `ui/` — HUD, guide, information, pause and settings scenes
- `project.godot` — engine settings and input mappings

Keep the `.gd.uid` and `.import` metadata files with their corresponding resources when moving files.
