# ELYNDRA — THE LAST ECLIPSE

A 2D side-scrolling Gothic dark-fantasy RPG built with Godot 4.8 Standard and GDScript.

## Current milestone

**Milestone 3 — Combat, progression, quests and narrative foundation (greybox prototype)**
- Godot 4.8 project configuration and main scene.
- Kael can move, jump, acquire the nearest enemy and attack automatically.
- Kael has health, defense and a defeat state; defeat pauses the encounter and offers a retry.
- Ashen Husk detects and pursues Kael, attacks at melee range, has health/defense and is removed when defeated.
- Combat damage uses the shared deterministic `CombatRules` helper.
- Character base statistics and equipment bonuses are defined as reusable Godot Resources.
- Kael's starting sword-cane and Victorian Trench Coat modify attack, range, maximum health and defense.
- Equipment slots are weapon, armor and accessory; one item per slot replaces the previous item.
- Recalculating equipment preserves Kael's current health percentage.
- InventoryState tracks item ownership and stack quantities independently of equipment slots.
- Equipped items remain owned; a new item must be owned before it can be equipped.
- The inventory ledger supports add/remove, stack limits, quantity queries and dictionary serialization.
- Save schema v3 stores current HP, owned inventory and equipped item IDs; v1/v2 saves migrate while retaining their existing player progress.
- Save and Load buttons in the inventory panel operate on local user:// JSON saves; the previous save is retained as a backup.
- If the primary save is invalid, loading attempts to recover from the backup.
- Press I to open the inventory; the panel pauses the encounter and displays owned items, stack counts and equipment bonuses.
- Equip and Unequip actions operate on owned equipment and refresh Kael's derived statistics.
- A persistent combat HUD displays health, attack, defense, range, Heavy Strike cooldown and defense state.
- Heavy Strike is a data-driven active skill resource, triggered with Q.
- Kael can dodge with Shift, gaining a short invulnerability window and a 1-second cooldown.
- Holding C guards against incoming damage, reducing a hit by 60%; guarding does not yet consume a resource.
- Kael and Ashen Husk briefly flash when taking non-lethal damage.
- World simulation follows Freeze World: no simulation advances while the game is closed.

## Run

1. Open Godot 4.8 Standard.
2. Import this repository by selecting the `project.godot` file.
3. Press **F5** to run the configured main scene.

Controls: **A/D** or **Left/Right** to move; **Space** to jump; **Q** to use Heavy Strike when an enemy is within skill range; **Shift** to dodge; hold **C** to guard; **J** to open the Quest Journal; **E** to talk to a nearby quest giver. Heavy Strike deals 2× current attack power and has a 5-second cooldown. If no movement input is held and Kael is not guarding or dodging, he automatically approaches and attacks the nearest enemy.

## Project structure

- `scenes/` — Godot scenes.
- `scripts/core/` — application state and save services.
- `scripts/character/` — base stat resources and deterministic derived-stat calculation.
- `scripts/equipment/` — equipment definitions and loadout slots.
- `scripts/combat/` — deterministic combat rules and combat state.
- `scripts/player/` — player controller.
- `scripts/enemies/` — enemy behavior.
- `resources/` — reusable character, equipment and skill data.
- `docs/` — architecture and development notes.
- `tests/` — headless combat and character-build test harness.

## Automated checks

After Godot has imported the project, run this from the repository root:

```sh
godot --headless --path . --script res://tests/test_combat_rules.gd
```

The combat harness checks combat damage, guard reduction, health bounds, Heavy Strike resource values and deterministic character-stat aggregation from Kael's base-stat and equipment resources. It also checks that replacing an item does not stack the old item's bonus, unequipping armor removes its modifiers, and changing maximum health preserves the current health percentage. It has been added but not executed in this environment.

## Validation status and limitations

This is still a greybox prototype. Godot 4.8 parsing, resource import and headless logic suites run in GitHub Actions. Windows graphical runtime validation, collision tuning and save-backup recovery still require local testing. CI success does not prove visual or input behavior in a Windows build.

Crafting, rarity, durability, random affixes, stamina costs, boss logic, full animation sets and final pixel art remain future work.

- ItemDefinition and ItemCatalog provide stable, data-driven item identity, categories, stack limits and descriptions.
- Ashen Husk enemies can drop 1–3 Ashen Shards with a configurable 75% default drop chance.
- Loot pickups are collected on contact and add owned items to Kael's inventory; a full/invalid stack leaves the pickup in the world.
- Godot CI runs separate headless combat, loot, quest objective and reward test suites.
- QuestDefinition supports data-driven objective resources; QuestProgressService tracks event type, target, required count and current count.
- Quest objectives advance from enemy defeats and successful item pickups; progress is capped at each objective requirement and ignores further events after completion.
- First Hunt is a provisional technical example: defeat one Ashen Husk, then claim five Ashen Shards and 40 XP. Its objective and narrative are not locked canon.
- Quest rewards are blocked until all defined objectives are complete and remain one-time claims.
- Kael tracks level, current XP progress (100 × current level per next level), claimed quest IDs and active/completed/rewarded quest progress.
- Save schema v5 persists quest objective progress and migrates v1–v4 saves forward.


## Quest journal prototype
- Press **J** to open the Quest Journal; the journal pauses world simulation and **J / Esc** closes it.
- The journal can accept the provisional First Hunt quest and claim its reward after all objectives are complete.
- The compact objective tracker appears in the upper-right while a quest is active or completed-but-unclaimed.
- The tracker hides after the reward is claimed. Objective progress updates from enemy defeat and successful item pickup events.
- First Hunt remains a technical example, not locked story canon. NPC quest givers, dialogue, branch choices and persistent consequence flags are implemented as reusable greybox systems; a full multi-quest catalog and final narrative content remain future work.


## NPC quest interaction prototype
- Walk within range of the provisional Wasteland Scout and press **E** to talk.
- The NPC dialogue accepts the First Hunt quest, shows current objective progress, and allows reward turn-in after completion.
- Dialogue pauses world simulation; press **E** or **Esc** to close.
- The NPC name, dialogue and placement are temporary greybox content, not locked story canon. Final NPC identity, voice and Chapter 1 dialogue will be authored during narrative review.


## Dialogue branching foundation
- Quest resources can define dialogue nodes and multiple player choices without hardcoding story text into the NPC controller.
- Each choice can route to another node and write JSON-safe consequence flags (boolean, number or string values).
- The selected node/choice history, current dialogue node and consequence flags are stored inside the existing quest progress save data (schema v5).
- A node can be terminal with no further choices. Broken or duplicate node IDs and missing branch destinations are rejected when accepting the quest.
- The First Hunt currently has no authored branch choices; this is reusable infrastructure awaiting Chapter 1 narrative approval.


## Chapter 01 narrative proposal
- `docs/narrative/CHAPTER_01_ASHES_THAT_REMEMBER.md` contains a proposed 35–55 minute vertical-slice route, story beats, quest chain, NPC role briefs, dialogue samples and branch consequences.
- The Scout, Pilgrim, Echo Fragment, missing inscription and all new dialogue/outcomes in that document are proposals, not locked canon.
- Quest definitions now support prerequisite quest IDs. A successor quest remains locked until every prerequisite reward has been claimed; the lock is reflected in the Quest Journal and NPC dialogue.
- The chapter route is not yet fully playable. Investigation emitters, quest sequence resources, final narrative approval and consequence integration remain future work.


## World inspection prototype
- The opening scene contains a provisional damaged waymarker prop.
- Walk within interaction range and press **E** to inspect it.
- World inspection emits a stable `interact` objective event to Kael and can advance matching quest objectives.
- One-time-per-player props cannot be repeatedly activated after save/load. Each one-time investigation clue must use its own stable target ID. Save schema v6 stores inspected world object IDs and migrates v1–v5.
- The shared E interaction controller selects the nearest eligible NPC or inspectable world object and displays the appropriate prompt.


## Multi-quest catalog prototype
- Quest definitions are grouped in a reusable `QuestCatalog` Resource with stable quest IDs.
- The Wasteland Scout greybox can present more than one request and shows each request's current state.
- The Quest Journal now lists every quest in the assigned catalog, with active objective counters, prerequisite lock reasons, reward status and accept/claim actions.
- The prototype catalog contains First Hunt and a follow-up waymarker inspection request. The latter is a technical integration example only; its title, placement and content are not locked story canon.
- Quest acceptance rejects already-claimed quest IDs, including older saves where a claim exists without a matching progress entry.


## Quest Journal filters
- The Quest Journal can filter the catalog by **All**, **Available**, **Active**, **Ready to Claim**, **Claimed** and **Locked**.
- Filter state is a presentation preference for the current journal session; it does not alter quest progress or save data.
- The list remains scrollable as more quest definitions are added.


## NPC relationship prototype
- NPCs use stable `npc_id` values; relationship scores are stored per NPC on the player and persist in GameState save schema v7.
- `NPCRelationshipService` clamps scores to -100..100 and exposes five configurable-by-threshold dispositions: hostile, wary, neutral, cordial and trusted.
- Dialogue choices may declare integer `relationship_changes` keyed by NPC ID. The special key `speaker` applies to the NPC currently speaking.
- A choice is recorded once per dialogue node, so its relationship changes cannot be farmed by replaying the same choice.
- Legacy save schemas v1-v6 migrate with empty relationship data and preserve their existing quest/world progress.
- The Wasteland Scout relationship is a greybox system example only. No NPC personality, dialogue, or Chapter 01 relationship arc is locked canon.


## Independent faction diplomacy prototype
- Diplomatic influence is tracked independently for each stable faction ID; the player does not automatically join a faction or gain command authority.
- Influence ranges from 0 to 100 with generic progression states: unnoticed, noticed, recognized, influential and key contact.
- Dialogue choices can declare integer `faction_influence_changes` keyed by faction ID. These deltas apply once with the selected choice.
- The Quest Journal displays the player's current independent faction influence records when any exist.
- Save schema v8 persists faction influence and migrates v1-v7 saves with zero influence while retaining prior progress.
- Faction IDs and state labels are technical placeholders. No faction names, doctrines, political positions or story outcomes are locked canon.


## Persistent world consequences prototype
- `WorldStateService` stores JSON-safe persistent world flags on the player save.
- Dialogue choices can set world flags once, alongside NPC relationship and faction influence effects.
- Inspectable world props can require exact world flag values before becoming interactable and can set additional flags when inspected.
- Save schema v9 persists world flags and migrates v1-v8 saves with empty world-state data while preserving existing progression.
- World flag IDs and the sample route/gate behavior are technical placeholders. No Chapter 01 route, faction, NPC or story outcome is locked canon.
