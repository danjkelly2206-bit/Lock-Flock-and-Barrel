# Godot project: flight test

Made with **Godot 4.8** (the editor is at `Godot_v4.8-stable_win64.exe` on the Desktop).

## Opening it
1. Run `Godot_v4.8-stable_win64.exe`.
2. In the Project Manager, choose **Import**, pick `C:\dev\PigeonGame\game\project.godot`, then **Import & Edit**.
3. Press **F5** (or the ▶ button) to play.

## Controls
| Key | Action |
|---|---|
| WASD / arrows | Walk (quiet, free) or steer in the air |
| Mouse | Look around |
| Space | Tap to hop. Hold in the air to climb (loud, drains stamina) |
| Hold left click | Boost: faster on the ground and in the air (drains stamina) |
| Hold right click | Nose dive: point almost straight down, whatever the camera does (free). Let go with Shift + a movement key held to pull out into a glide, or Shift alone to flutter |
| Shift + WASD | Glide (free). W glides where the camera points, A/D off to the sides, S turns you round; up and down follow the camera. Look down to speed up, steeply down to tuck into a dive, up to slow down. Look level again to pull out: the pigeon swoops and keeps its speed |
| Shift alone | Flutter: brake to a slow drift and come down gently. High up it flaps properly (loud, drains stamina); within 4.5 m of the ground it's small, free flutters. Press a movement key to glide off, let go of it to flutter again: they blend smoothly |
| E | Perch on a yellow disc nearby. E or Space again to take off |
| Esc | Free the mouse (click the game to grab it again) |

Stamina (600, and infinite for now: untick `infinite_stamina` under **Stamina** to test costs) refills on the ground when not boosting, and fast on a perch. Falling off the map puts you back at the start.

Movement is smoothed like an analogue stick: the keys tilt a virtual stick gradually, and the pigeon speeds up, slows down and turns gradually. Change how it feels with the **Smoothing** numbers on the Pigeon node (higher = snappier).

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

### Boost lift while gliding
`glide_boost_lift_percent` (under **Gliding**) sets how much of the boost pushes you upward while gliding, including swooping up out of a dive. Forward speed always gets the full boost. Measured: height regained in a 4-second swoop after a 1-second nose dive, looking up:

| Setting | Height regained |
|---|---|
| No boost held | 9.1 m |
| 0% | 9.8 m |
| 10% | 10.6 m |
| **20% (current)** | 11.4 m |
| 30% | 12.2 m |
| 50% | 13.7 m |
| 100% | 17.7 m |

Measured with `glide_drag` at 2.5.

### Landing
Coming in fast (over 5 m/s) and descending within about a metre of the ground **while holding Shift** triggers a landing flare, whether you have stamina or not: nose up, wings spread, braking hard down to a gentle touchdown. Very fast falls, like a nose dive, start flaring a bit higher, just high enough to stop in time. Settings under **Landing**: `flare_height`, `flare_min_speed`, `flare_decel` (forward braking), `flare_fall_brake` (fall braking), `flare_target_speed`, `flare_sink`. Flaring faster than `bounce_trigger_speed` (17 m/s, so in practice out of a nose dive) bounces the pigeon up about 0.6 m, then it flutters down at `flutter_sink` (1 m/s) with quick small wing beats, braking as it goes. A movement key glides you off in that direction. If you're holding right click when you bounce, the nose dive waits until you press it again. Looking up brakes forward speed harder (`flutter_look_up_brake_percent`, 20%). Letting go of Shift ends the flutter and you drop, so letting go too high means a hard landing (pressing Shift again near the ground can still flare). It's free. A nose dive starts braking 3–4 m up, so that flutter takes about 5 seconds. Without Shift there is no flare: touching down faster than `hard_landing_speed` (6 m/s) shows **Hard landing!** on the HUD and fires the pigeon's `landed` signal, ready for knock-downs and damage later. Floor friction is `ground_decel` under **Smoothing** (now 12, was 9).

### Turning
The pigeon tracks a heading that always turns the short way round, so even a full 180 degree flick of the camera swings it round without stopping, and the body faces that heading. Turn speeds, in radians per second: `ground_turn_rate` and `air_turn_rate` (under **Smoothing**), `glide_heading_rate` (under **Gliding**). Higher follows the mouse more tightly.
## Running the automated check
From `C:\dev\PigeonGame`:
```
& "$env:USERPROFILE\OneDrive\Desktop\Godot_v4.8-stable_win64_console.exe" --headless --path game -s res://tests/flight_check.gd
```
