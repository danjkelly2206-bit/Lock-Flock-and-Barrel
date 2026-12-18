---
tags: [pigeon-game, tech]
status: rough draft
updated: 2026-12-17
---
# Engine and tech

Back to [[00 Home]] · Related: [[08 Scope and roadmap]], [[02 Heist gameplay]]

## Engine options
| Engine | Language | Good | Bad | Fit |
|---|---|---|---|---|
| **Godot 4** | GDScript, which is close to Python, or C# | Free, lightweight, and skills carry over to other games. Exports for itch.io and Steam | You build the camera and flight yourself. 3D tools are less mature than Unity's | **Best fit** for this single-player design |
| **Roblox Studio** | Luau, which you already know | Third-person character and camera are ready. Free hosting, a huge audience, a username for anonymity, and built-in payments | Players expect multiplayer, and **slow motion can't work on a shared server**. Cashing out needs 30,000 earned Robux, about $114. Skills carry over less | Good if you'd turn it into **co-op, with each player as one pigeon** |
| Unity | C# | Huge number of tutorials and assets | Heavier to learn | Workable |
| Unreal | C++ or Blueprints | Excellent 3D | Far too heavy for this | No |
| Rust (Bevy) | Rust | Fast, and you'd learn Rust | No editor, so you build your own tools. Slow for a beginner | No, though Rust could suit small side tools |
| JS (three.js) | JS | Runs in a browser | You'd effectively build an engine | No |

> [!success] Decided: Godot 4, solo story mode (2026-12-17)
> For the foreseeable future, the game is a **single-player story**. Godot fits features such as slow motion and switching between birds, and GDScript will feel familiar from Python. Roblox was ruled out because it makes multiplayer easy but slow motion awkward.

## Possible later: party spin-off
Not planned. This note just records how it could work if it ever happens.
- **A separate spin-off,** reusing the story mode's pigeons, guards and art.
- **2 to 4 players, one pigeon each.** Nobody switches birds, so slow motion isn't needed.
- **A shared camera looking down from above,** which is far simpler than one third-person camera per player.
- **Local play first,** on one screen. On Steam, Remote Play Together lets friends join online without any online code.
- **Real online play only if the spin-off takes off,** because syncing, lag and servers are among the hardest things to build.

> [!tip] One habit that keeps this open
> Make pigeons respond to simple commands, such as "fly here", "grab" or "use ability", rather than reading the keyboard directly in their code. The player and your orders system both send these commands. Later, another player could send them too. It costs almost nothing now and also makes the orders system in [[02 Heist gameplay]] easier to build.

Roblox's cash-out figures are from its [DevEx documentation](https://create.roblox.com/docs/production/monetization/developer-exchange) (December 2026).

## Godot pitfalls, from the research
- A developer who shipped a 3D Godot game reported **editor crashes 2–3 times a day** and scenes that silently reverted. Commit to git often.
- Import models as **glTF**, not .blend files, and use **GDScript** rather than C#.
- Godot's animation retargeting only maps humanoid skeletons automatically, so every pigeon animation is hand work. Use **one shared pigeon rig**, with colours and accessories for each specialist.
- Godot is commercially proven for 3D: *Buckshot Roulette* has sold 8M+ copies, and *Road to Vostok* was made by a solo developer. Godot made up 7.1% of Steam releases in 2025.

See [[12 Market research]].

## Flight controls
**For the demo: hop, glide and perch** (see [[08 Scope and roadmap]]). Bird game devlogs keep reporting the camera fighting the bird and players finding flight disorienting, so full flight waits until after the go/no-go test.

When flight does come, keep it arcade-style, not realistic:
- While flying, the pigeon moves forward on its own, and the mouse or stick steers.
- One key flaps upward, one dives, and releasing both levels out automatically.
- No stalling or crashing. Bumping into a wall just bounces you off.
- **Landing snaps to highlighted perches**, such as benches, ledges and signs.
- Walking on the ground uses a simple character controller.
- The camera follows from behind and moves in closer near walls.

## Technical notes
- **Pigeon states:** walking, flying, gliding, perched, carrying, netted.
- **Guard states:** patrolling, suspicious, alerted, chasing, searching.
- **Guard paths:** use the engine's navigation tools.
- **Slow motion:** lower the game's time scale while keeping the crew wheel at full speed. Godot has `Engine.time_scale`; check how menus behave in testing.
- **Data in files:** keep pigeons, upgrades, loot and prices in data files, so balancing doesn't mean editing code.
- **Saving:** build it early. Adding it later is painful.

## Art and sound
- **Style:** simple low-poly 3D, which looks clean and is quick to make.
- **Free assets:** Kenney and Quaternius publish free 3D packs, but check each pack's licence.
- **Pigeon model:** buy one or make a simple one. Animation matters more than detail.
- **Sound:** coos, flapping, footsteps and alarm stings, from free packs with proper licences.
- **Budget:** €0–30 for assets. No new hardware needed, though a cheap controller helps test the flight.
