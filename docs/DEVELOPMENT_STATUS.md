# ELYNDRA — Development Status

## Milestone 1 — Project foundation
- [x] Godot 4.8 project configuration and startup scene.
- [x] Initial Kael greybox scene and camera.
- [x] Versioned in-memory GameState and JSON save service.
- [x] GitHub Actions Godot 4.8 headless import and logic-test workflow.
- [ ] Windows graphical runtime and save-backup recovery validation.

## Milestone 2 — Core combat loop and character build (greybox)
- [x] Deterministic combat rules, Kael health/defeat, Ashen Husk pursuit and melee attacks.
- [x] Game-over overlay, retry flow, combat HUD and hit feedback.
- [x] Heavy Strike, dodge and guard prototype.
- [x] CharacterStatBlock, EquipmentDefinition, EquipmentLoadout and derived-stat calculations.
- [x] Sword-Cane and Victorian Trench Coat starting equipment.
- [x] Inventory ownership, stack quantities, equipment ownership rules and inventory UI.
- [x] Loot item definitions, Ashen Shard drops and world pickups.
- [x] Live save/load integration with player health, inventory and equipment.
- [x] Headless combat, character build, inventory and loot tests in Godot CI.

## Milestone 3 — Player progression and quest foundation
- [x] QuestDefinition resources and one-time QuestRewardService.
- [x] Kael level and current XP progression; next-level threshold is 100 × current level.
- [x] Save schema v4 stores claimed quest IDs and migrates v1–v3.
- [x] QuestObjectiveDefinition resources with stable objective/event/target IDs and required counts.
- [x] QuestProgressService supports quest acceptance, multiple independent objectives, capped event increments and completion status.
- [x] Enemy defeat and successful loot collection emit objective events to Kael.
- [x] Quest rewards are gated until every defined objective is complete.
- [x] Save schema v5 stores active/completed/rewarded objective progress and migrates v1–v4.
- [x] Headless tests cover objective matching, multiple counters, completion gating, reward idempotency and save restoration.
- [x] Quest Journal with accept/claim actions and pause-safe open/close behavior.
- [x] Compact active-objective HUD with live objective counters and completion state.
- [x] Headless UI tests for journal open/close, pause restoration, tracker visibility and reward flow.
- [x] Proximity-based NPC quest interaction with E prompt, quest acceptance and reward turn-in.
- [x] NPC dialogue pauses the world and displays objective progress.
- [x] Headless tests cover proximity detection, acceptance, objective completion, reward turn-in and pause restoration.
- [x] Data-driven dialogue node and choice resources with validated branch destinations.
- [x] Persisted choice history and JSON-safe consequence flags inside quest progress (save schema v5).
- [x] NPC dialogue UI renders authored choices and advances to the selected follow-up node.
- [x] Headless tests cover valid/invalid branches, one-time node choices, consequence flags and save/load.
- [ ] Runtime validation in a Windows Godot 4.8 graphical build.

## Quest prototype scope note
- First Hunt is currently a technical example, not locked narrative canon.
- Its provisional objective is to defeat one Ashen Husk (defeat_enemy / ashen_husk).
- Successful item pickups can advance collect_item objectives; future NPC/world interactions can use the generic interact event type.
- The tracker stores a snapshot of objective metadata and counters in the save, so existing saves do not depend on reloading changed objective resource definitions.
- Rewards are only claimed after all objective counters reach their required values. Duplicate event bursts and duplicate reward claims do not add progress or rewards after completion.

## Current limitations
- Character visuals and combat feedback remain greybox; final PixelLab pixel art is not integrated.
- Quest Journal and objective HUD are implemented for the provisional First Hunt. NPC quest giver, dialogue hand-in UI and a full quest catalog remain future work.
- The dialogue branch framework is implemented, but First Hunt has no authored choices yet; narrative consequences and faction/relationship integrations await story review.
- Companion arcs, bosses, crafting and advanced world simulation remain future milestones.
- Windows graphical runtime, collision tuning, animation quality and save recovery still require validation.
- Freeze World remains in effect: no simulation advances while the application is closed.

## Next implementation priorities
1. Author Chapter 1 dialogue and meaningful quest branches after the story route is reviewed.
2. Connect consequence flags to faction, relationship and world-state systems.
3. Add quest prerequisites and multi-step quest chains.
4. Validate the integrated vertical slice in a Windows Godot 4.8 build.
