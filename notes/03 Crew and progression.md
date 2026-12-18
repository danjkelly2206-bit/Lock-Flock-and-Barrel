---
tags:
  - pigeon-game
  - design
status: rough draft
updated: 2026-12-17
---
# Crew and progression

Back to [[00 Home]] · Related: [[02 Heist gameplay]], [[04 Fence and economy]]

## Main team
- 3 slots at the start, rising to 5. Each new slot is unlocked by a story heist.
- Every pigeon has **one role, one ability and one movement trick**.
- Any pigeon can be levelled up, so there's no single bird that goes on every heist.

## Roles
| Role | Job | Example abilities | Example movement tricks |
|---|---|---|---|
| Scout | Spot guards and mark loot | **Mark:** shows guards to the whole team | **Hover:** hang silently in the air |
| Snatcher | Grab and carry | **Quick grab:** steal without stopping | **Dive:** a fast drop from height |
| Distractor | Pull guards away | **Poop bomb**, **Coo call** | **Barrel roll:** dodge a net |
| Muscle | Fight back and scare | **Wing slap**, **Puff up** to scare small animals | **Charge:** a short rush |
| Specialist | Open things | **Beak pick:** opens bins, zips and latches | **Tight squeeze:** fit through vents |

More movement tricks: glide, wall kick, and playing dead to fool a guard.

## Henchmen
These are cheap, can't be upgraded, and take a cut of the loot, which gives chips something to be spent on.

| Henchman | Does | Can't |
|---|---|---|
| Rookie pigeon | Carries small amounts | Use abilities |
| Rat | Causes ground distractions | Fly |
| Squirrel | Reveals hidden stashes, or buries loot to collect later | Carry much |
| Crow (later) | Steals shiny things from high places | Stay quiet |

Up to 4 henchmen per heist, depending on hideout upgrades.

## Condition
```mermaid
flowchart LR
  Fresh -->|heist| Tired
  Tired -->|heist| Injured
  Tired -->|rest a day| Fresh
  Injured -->|rest 2 days, or pay to heal| Fresh
```
- A tired pigeon has lower stats. An injured pigeon can't go on heists.
- Upgraded nest beds at the hideout make recovery faster.
- Days end when the player chooses, never in real time.

## Stats
| Stat | Affects |
|---|---|
| Speed | Flying and walking speed |
| Stamina | Flying time before needing a perch |
| Carry | How much loot it can carry |
| Stealth | Noise, plus how quickly guards notice it |
| Grit | Hits it can take before being netted |

## XP and levels
- Pigeons earn XP by doing their role well: Scouts by marking, Snatchers by stealing, and so on.
- Each level adds a stat point that you place.
- The movement trick unlocks halfway through (level 5 of 10) and improves at max level.
- **Rarity:** Common, Uncommon, Rare, Legendary. Rarer birds need more XP but reach higher stats and get stronger tricks.

## Recruiting
| Source | Gets you |
|---|---|
| Story heists | Named pigeons with personalities |
| Areas you take over | Local pigeons join your family |
| Rescues from the pound | Strays who owe you a favour |
| The fence | Recruits for chips, shown upfront |

> [!caution] Avoid paid random packs
> Paid loot boxes are treated as gambling in some countries, and platforms have rules about them. Keep recruiting fair and visible.

## Later: gear
Small disguises, such as a tiny hat that lowers how noticeable a pigeon is. They're funny and cheap to add, so they suit a later update.
