---
tags: [pigeon-game, home]
status: rough draft
updated: 2026-12-17
---
# Lock, Flock and Barrel: home

**Name:** *Lock, Flock and Barrel* (chosen 2026-12-18; not yet checked on Steam or for trademarks)

> [!summary] Pitch
> Run a pigeon crime family. Plan heists, pick a crew of specialist birds and street animals, and steal your way across the city without getting netted.

## Notes
| Note | What's in it |
|---|---|
| [[Original idea dump]] | Your plan, word for word |
| [[01 Feedback on your ideas]] | Keep, change or later, for every idea |
| [[01b Feedback 2]] | Your clarity update, with feedback on each point |
| [[02 Heist gameplay]] | Moving, sneaking, guards, switching, getting caught |
| [[03 Crew and progression]] | Roles, henchmen, condition, stats, XP, recruiting |
| [[04 Fence and economy]] | Chips, loot, daily prices, what chips are spent on |
| [[05 City map and radar]] | Areas, unlock order, radar, heat |
| [[06 Story, tone and theme]] | Characters, story outline, other themes |
| [[07 Engine and tech]] | Godot (decided), flight controls, art, possible party spin-off |
| [[08 Scope and roadmap]] | Prototype phases and the realistic 2027 target |
| [[09 Similar games]] | Inspirations and close competitors |
| [[10 Open questions]] | Decisions still to make |
| [[11 Name ideas]] | 100 options for the final name |
| [[12 Market research]] | Every similar game, how crowded each niche is, and the risks |

## Biggest decisions
> [!warning] 1. This is much bigger than the idle game
> A 3D game with flight, stealth AI and crew switching is a multi-year project at 10 hours a week. The late-2027 target is a **go/no-go demo: 3 pigeons, one guard type, the park and 3 heists**. See [[08 Scope and roadmap]].

> [!info] Market research (2026-12-18)
> No game matches the full design, but the space around it is filling fast. **Pigeon Gang** (co-op pigeon heists) launches on 20 January 2027, and a wave of 3D bird-theft games follows in 2027. Lead with heist comedy, keep the pigeons as mascots, and make crew switching the hook. See [[12 Market research]].

> [!warning] 2. Flight is the biggest risk
> Prove that moving around a park is fun on its own before building anything else. The demo uses simple hop, glide and perch movement, and full flight comes after the go/no-go test. See [[07 Engine and tech]].

> [!success] 3. Decided: Godot, solo story mode
> The game is single-player for the foreseeable future. A party spin-off could come later. See [[07 Engine and tech]].

## Core loop
```mermaid
flowchart LR
  A[Check fence prices] --> B[Pick heist on radar]
  B --> C[Choose crew and henchmen]
  C --> D[Heist]
  D --> E[Sell loot to the fence]
  E --> F[Upgrade, heal, recruit]
  F --> G[End the day]
  G --> A
```
