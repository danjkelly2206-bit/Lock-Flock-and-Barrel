# Godot project: flight test

Made with **Godot 4.8** (the editor is at `C:\dev\Godot\Godot_v4.8-stable_win64.exe`).

## Opening it
1. Run `Godot_v4.8-stable_win64.exe`.
2. In the Project Manager, choose **Import**, pick `C:\dev\PigeonGame\game\project.godot`, then **Import & Edit**.
3. Press **F5** (or the ▶ button) to play.

## Controls
| Key | Action |
|---|---|
| WASD / arrows | Walk (quiet, free) or steer in the air |
| Mouse | Look around |
| Space | Hop on the ground. In the air: flap (loud, costs 12 stamina) |
| Hold Shift | Glide (slow fall, drains stamina slowly) |
| E | Perch on a yellow disc nearby. E or Space again to take off |
| Esc | Free the mouse (click the game to grab it again) |

Stamina refills slowly on the ground and fast on a perch. Falling off the map puts you back at the start.

## Files
| File | What it does |
|---|---|
| `scenes/main.tscn` | The test scene: park, pigeon, HUD |
| `scenes/pigeon.tscn` | The grey-box pigeon, its collision and the camera |
| `scripts/pigeon.gd` | Movement, flight states, stamina, perching, noise |
| `scripts/park.gd` | Builds the grey-box park from code. Add perches with `_perch()` |
| `scripts/hud.gd` | Stamina bar, state, noise and prompts |
| `tests/flight_check.gd` | Automated check that plays the pigeon and prints PASS or FAIL |

## Tuning
Select the **Pigeon** node in `main.tscn` and change the numbers in the Inspector (speeds, gravity, stamina costs, perch range). This is the main job of the flight test: tweak until moving feels good.

## Running the automated check
From `C:\dev\PigeonGame`:
```
C:\dev\Godot\Godot_v4.8-stable_win64_console.exe --headless --path game -s res://tests/flight_check.gd
```
