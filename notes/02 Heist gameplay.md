---
tags: [pigeon-game, design, gameplay]
status: rough draft
updated: 2026-12-17
---
# Heist gameplay

Back to [[00 Home]] · Related: [[03 Crew and progression]], [[07 Engine and tech]]

## Heist flow
1. **Briefing:** see the level layout, known guards, loot and today's fence prices.
2. **Crew:** choose main pigeons and henchmen. Tired or injured birds are marked.
3. **Entry:** pick an entry point, such as a rooftop, an open window or a bin.
4. **Heist:** sneak or swarm, switching pigeons as needed.
5. **Escape:** bring loot back to the exit before stamina runs out or the alarm timer ends.
6. **Results:** loot, XP, who was caught, and heat gained.

## Moving
| Mode | Speed | Noise | Stamina | Notes |
|---|---|---|---|---|
| Walking | Slow | Quiet | None | Pigeons are expected on the ground, so humans pay less attention |
| Flying | Fast | Loud flapping | Drains | Reaches rooftops, windows and vents |
| Gliding | Medium | Quiet | Slow drain | Unlocked by a movement trick, or after a dive |
| Perching | – | Silent | Refills | Landing snaps to highlighted perches |
| Carrying | Slower | Louder | Drains faster | Heavy loot needs two birds or a henchman |

## Detection
- **Vision cones:** guards see in a cone, and more attention fills a **suspicion meter**.
- **Noise rings:** flapping, dropping loot and fights make a visible ring, and guards inside it come to look.
- **Guard states:** patrolling → suspicious → alerted → chasing → searching → back to patrolling.
- **Alarm:** a fully alerted guard raises the alarm, which starts a countdown and brings extra guards. This is how swarming plays out.

## Guards
| Guard | Threat | Counter |
|---|---|---|
| Park keeper | Slow, wide vision | Sneak behind, or distract |
| Café owner with broom | Swats birds near tables | Distract from the other side |
| Child | Chases birds for fun and is loud | Lure away with crumbs |
| Dog | Smells hidden birds | Rat distraction, or fly high |
| Cat | Fast, climbs to perches | Muscle scares it; stick together |
| Security guard and cameras | Cameras watch whole rooms | Scout marks cameras; poop on the lens |
| Pest control | Nets and cages | Barrel roll to dodge; free caged birds |
| Hawk (later) | Hunts in open sky | Stay low and under cover |

## Switching and orders
- Hold a key to open the **crew wheel**. The game slows to about 20% speed while it's open.
- Pick a pigeon to control, or give an order to one you aren't controlling:
  - **Hide:** stay perched and silent.
  - **Follow:** stay with the pigeon you're controlling.
  - **Go here:** fly to a marked spot.
  - **Use ability:** for example, distract this guard.
- Uncontrolled pigeons only do what they're told. They need no smart AI, which keeps the work manageable.
- Henchmen take simple orders too, such as "rat, cause a distraction here".

## Stealth or swarm
| | Stealth | Swarm |
|---|---|---|
| Speed | Slow | Fast |
| Loot | All of it, if done well | Quick grabs only |
| Risk | Low, if careful | High, with alarm and nets |
| Heat gained | Little | A lot |
| Best crew | Scout, Specialist | Snatchers, Muscle, henchmen |

## Getting caught
- A pigeon with no Grit left is **netted** and drops whatever it was carrying.
- Netted pigeons go into the **pest control van**. A teammate can peck the cage open before the van leaves.
- If the van leaves, the pigeon goes to **the pound**. You get it back by paying bail or running a rescue heist.
- The heist only fails if **every main pigeon** is netted. Loot already brought out still counts.
- Pigeons never die. Getting caught keeps the tone silly and suits all ages.

## Heist types
| Type | What it is | When |
|---|---|---|
| Snatch | Small, quick, one main target | From the start |
| Big score | Several stages and lots of loot | Mid-game |
| Story heist | Unlocks areas, crew slots and recruits | Through the story |
| Rescue | Free pigeons from the pound | After someone is caught |
| Turf war | Push seagulls out of an area | Later |

## Score
Each heist earns 1 to 3 **feathers**, based on loot, birds caught and alarms raised. Replaying for more feathers gives levels lasting value.
