---
tags: [pigeon-game, roadmap]
status: rough draft
updated: 2026-12-18
---
# Scope and roadmap

Back to [[00 Home]] · Related: [[12 Market research]], [[07 Engine and tech]], [[10 Open questions]]

> [!warning] Scope: updated after the market research
> At 10 hours a week there are about **500 hours** before a late-2027 demo. The full design is about 1,000–1,500 hours, which is less than one full-time developer year. Every comparable hit had a team, funding or a publisher. The demo is therefore cut right down, and it's treated as a **go/no-go test**, not just a milestone. See [[12 Market research]].

## The demo
| In | Out (until after the go/no-go test) |
|---|---|
| **3 pigeons**: Scout, Snatcher, Distractor | The other roles, rarity, movement tricks |
| **One guard type**: the park keeper | Dogs, cats, cameras, pest control |
| **One small, dense area**: the park | Every other area, the city map, taking over areas |
| **3 heists** in the park | Free agents, wages, fatigue, the fence |
| Simple **hop, glide, perch** flight plus walking | Full free flight |
| Crew wheel with slow motion, orders: hide and follow | Henchmen |
| Knocked out, revive, fail rule | Van, bail, rescue heists |
| Alert, then Scatter or Swarm | City-wide heat |
| Stolen chips go straight to your funds, plus a results screen | Fence prices, the stash |
| A simple hideout Home tab with the lineup | The other hideout tabs |

> [!note] This replaces "5 birds in the beta, 10 in the demo"
> That plan, from [[01b Feedback 2]], moves to after the go/no-go test. Fatigue, wages and free agents only matter once the roster is big, so they all move together. You can reverse this if you disagree. See [[10 Open questions]].

## Phases to the demo
Times assume 10 hours a week.

| Phase | Weeks | Build | Done when | If it fails |
|---|---|---|---|---|
| 0. Flight test | 1–2 | One shared pigeon rig walking, hopping, gliding and perching, with stamina, in a grey park | Moving around is fun for 10 minutes with no goal | Simplify further: more walking, shorter glides |
| 1. Stealth basics | 3–5 | Park keeper with a vision cone and noise rings, chips under a bench, getting knocked out, an exit | Sneaking to the chips feels tense | Make the guard easier to read before adding anything |
| 2. Crew | 6–9 | 3 pigeons, crew wheel with slow motion, hide and follow orders, one ability each, revive, the fail rule | Switching feels smooth and clever | Cut orders, or make switching instant |
| 3. Early itch.io test | 10–11 | Publish the rough prototype free on itch.io, and post 3–5 short clips | Some strangers play it and react | Rethink the hook before building more (see below) |
| 4. Heists | 12–15 | 3 heists in one dense park, Alert then Scatter or Swarm, results screen | Each heist can be planned in more than one way | Cut to 2 heists |
| 5. Playtest | 16–18 | 5–10 people play. Fix the worst problems. Basic sound | Strangers finish all 3 heists | Fix what testers struggle with first |
| 6. Demo | 19–22 | Art pass, Home tab, menus, saving, free release on itch.io | It's public | – |

**About 22 weeks of work.** With exams, that means finishing around late 2027.

## Go/no-go test
Decide the numbers **before** the demo goes public. Without targets set in advance, it's tempting to explain away weak results. In the research, **no game that did badly on itch.io went on to succeed on Steam**.

Suggested targets for the first month on itch.io, to adjust before release:
- [ ] 1,000+ page views and 300+ plays without paid promotion
- [ ] Unprompted comments asking for more, or clips made by players
- [ ] At least one clip of yours goes well beyond your usual views

| Result | Next step |
|---|---|
| Hits most targets | Make a Steam page and start the full game |
| Mixed | Change the hook or the clips, and test again |
| Misses | Keep what you learned, and move on or make a much smaller game in this world |

## After a "go"
1. **Steam page.** The $100 fee is almost the whole budget, so pay it only after a "go". The Coming Soon page must be live at least 2 weeks before launch, and earlier is much better for wishlists.
2. **Next Fest.** The February 2027 fest was cancelled, and each game gets only one. Aim for the October 2027 fest or one in 2028, entering with 1,000+ wishlists if possible. Games with under 1,000 gained a median of only 322.
3. **The management layer (the beta):** more roles, 2 birds per role, free agents, wages, fatigue, the fence, the city map, the other hideout tabs.
4. **More areas:** the café row first, then expand area by area.
5. **A party mode is commercially more important than first thought.** The breakouts in this genre are co-op. Keep pigeons responding to simple commands so a party mode can be added later. See [[07 Engine and tech]].

## Positioning, from the research
- **Lead with heist comedy, with the pigeons as mascots.** Heist plus Funny is the strongest-performing tag pairing. Birds and Flight are the weakest, with median revenue around $290 and $460.
- **Your hook is switching between specialist pigeons mid-heist.** No 3D third-person stealth heist game does it. The pitch: "*Sly Cooper* with pigeons".
- **Make it easy to clip.** A swarm lifting a sandwich off a café table, or a pigeon dive-bombing a guard, reads in 3 seconds. Slow-motion switching needs a clear moment, so design one.
- **Avoid raccoons** for henchmen and branding. They're the default heist animal now.
- **Watch Pigeon Gang (20 January 2027)** and the 2027 wave of bird-theft games. Play their demos, and note what they don't do: solo planning, crew roles, and the crime family.

## Money: be realistic
- The typical Steam game in 2025 earned about **$249**. About 7% of debut games reach 25,000 copies.
- A well-made small animal stealth game usually ends up with **tens to low hundreds of reviews, roughly $5K–120K gross**.
- 7,000 wishlists works out to roughly $25K–50K gross. That would be a good result, not a floor.
- **2027 income: none expected.** If €10 a week still matters, it needs a separate small project.

## Main risks
| Risk | How to contain it |
|---|---|
| Flight camera and controls | Hop, glide and perch in the demo, tested in weeks 1–2 |
| Animation for every bird | **One shared pigeon rig**, with colours and accessories for each specialist |
| Godot editor crashes and lost scenes | Commit to git often. Import glTF rather than .blend files. Use GDScript |
| Guard AI growing forever | One guard type, a fixed list of states, no new behaviours until after the demo |
| Motivation over two years | Short phases with visible results, itch.io feedback at week 10, faceless devlog clips |
| EU seller address rules | Check whether Steam requires a public address before selling under a pseudonym |
