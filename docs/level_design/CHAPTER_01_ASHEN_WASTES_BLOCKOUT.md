# Chapter 01 — Ashen Wastes Vertical Slice Blockout

**Status:** PROPOSED LEVEL DESIGN / NOT CANON  
**Purpose:** A production-ready spatial plan for a compact first playable chapter slice. This document does not claim that the scene geometry or assets already exist.

## Player experience goals

1. Teach movement, spacing, dodge, guard and basic attack without a tutorial wall of text.
2. Establish Kael as vulnerable and observant, not immediately powerful.
3. Introduce the Scout through a deliberate conversation before a quest is accepted.
4. Stage one readable Ashen Husk encounter with room to retreat.
5. Let the damaged waymarker and echo site carry story through environmental inspection.
6. End the slice on an accountable three-way decision, not a false cliffhanger that erases player choice.

## Route overview

| Beat | Space | Gameplay purpose | Narrative delivery |
|---|---|---|---|
| 01 | Ash approach | Safe movement and visual orientation | Establish ash, ruins and distant silhouette |
| 02 | Damaged waymarker | First inspectable | Damaged inscription; no explanation of its origin |
| 03 | Scout overlook | First NPC meeting | Pre-acceptance dialogue; player may accept, defer or leave |
| 04 | Narrow rubble lane | First combat space | Ashen Husk patrol and clear retreat lane |
| 05 | Returning path | Revisit changed context | Scout acknowledges survival, not sudden heroism |
| 06 | Echo site | Investigation beat | Broken voice / sensory fragment, not complete exposition |
| 07 | Inscription pocket | Optional exploration loop | Three trace props encourage comparison |
| 08 | Pilgrim rest point | Second NPC meeting | Competing interpretation and missing-record motive |
| 09 | Witness clearing | Chapter decision | Disclose, conceal or defer; consequences recorded distinctly |

## Spatial and encounter rules

- Keep a safe route around the first combat arena; do not force a no-win corridor.
- Give the Ashen Husk a visible approach lane and enough horizontal distance for the player to read its attack.
- Do not put the NPC interaction trigger inside the enemy's immediate aggro radius.
- Keep inspectable props at different heights or silhouettes so players can distinguish them from decoration.
- Use foreground occlusion sparingly; never hide Kael or an enemy during attack telegraphs.
- A returning route may gain a changed NPC line or subtle environmental state, but no large world simulation is required for this vertical slice.
- The world freezes when the game closes; no offline progress is introduced.

## Interaction and quest-event contract

Stable proposed target IDs:
- `ch01.damaged_waymarker`
- `ch01.echo_site`
- `ch01.inscription_trace_a`
- `ch01.inscription_trace_b`
- `ch01.inscription_trace_c`
- `ch01.scout`
- `ch01.pilgrim`

Each deliberate inspect/interact action should emit one stable `interact` event with the target ID. Do not emit repeated events every frame while the player remains in range. NPC dialogue start and world inspection should not be conflated unless the current interaction contract explicitly maps both to the same target.

## Camera and staging

- Keep a stable side-scrolling camera with enough lead room in the direction of travel.
- Use layered parallax only where it improves depth; no camera shake during ordinary dialogue.
- Frame NPC meetings with both speaker and Kael visible where possible.
- For the echo, briefly reduce competing VFX and ambient motion so the player notices the audio/visual cue.
- Keep the final decision UI readable and pause-safe; the world should not continue damaging Kael while the choice is open.

## Greybox acceptance criteria

- All nine beats can be traversed without soft-lock.
- First combat can be escaped and retried.
- NPCs cannot be hit by player attacks unless the design explicitly enables friendly-fire.
- Every quest objective target exists in the level registry.
- Each inspectable target emits exactly one event per successful inspection, with repeat behavior defined.
- Quest progression survives save/load at each completed objective.
- Each final choice persists across save/load and is not applied twice.
- No quest starts merely because the player approached an NPC; explicit Accept remains required.

## Deferred beyond this slice

- Full open-world streaming.
- Faction patrol simulation and political economy.
- Procedural dungeon generation.
- Companion combat AI.
- Infinite New Game Plus.
- Offline world simulation.

These systems remain part of the broader ELYNDRA direction, but they must not block the first coherent playable chapter.
