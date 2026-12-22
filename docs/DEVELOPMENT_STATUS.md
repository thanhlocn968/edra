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
- [x] Save schema v6 stores one-time world inspection IDs and migrates v1–v5.
- [x] Save schema v7 stores NPC relationship scores and migrates v1–v6 with neutral defaults.
- [x] Save schema v8 stores independent faction influence and migrates v1–v7 with zero influence.
- [x] Save schema v9 stores persistent world-state flags and migrates v1–v8 with empty world state.
- [x] WorldStateService validates and stores JSON-safe persistent facts and evaluates exact-value requirements.
- [x] Dialogue choices can set persistent world-state flags once alongside NPC and faction consequences.
- [x] Inspectable props can be gated by world flags and can write new world facts when interacted with.
- [x] Headless tests cover dialogue-to-world changes, gated props, interaction consequences and save migration.
- [x] FactionInfluenceService tracks independent influence per stable faction ID without implying membership.
- [x] Dialogue choices can apply one-time diplomatic influence deltas to multiple faction IDs.
- [x] Quest Journal displays independent faction influence and progression states.
- [x] Headless tests cover influence tiers, bounds, dialogue effects, duplicate-choice protection and save migration.
- [x] NPCRelationshipService supports bounded relationship scores and hostile/wary/neutral/cordial/trusted dispositions.
- [x] Dialogue choices can apply one-time relationship deltas to the current speaker or explicitly named NPC IDs.
- [x] NPC interaction displays the current relationship disposition.
- [x] Headless tests cover relationship thresholds, bounds, dialogue application, duplicate-choice protection and save migration.
- [x] Headless tests cover objective matching, multiple counters, completion gating, reward idempotency and save restoration.
- [x] Data-driven QuestCatalog Resource groups multiple QuestDefinition resources by stable IDs.
- [x] Quest Journal lists catalog quests with objective counters, prerequisite locks, and per-quest accept/claim actions.
- [x] Quest Journal filters catalog entries by all, available, active, ready-to-claim, claimed and locked states.
- [x] Headless tests cover locked and claimed journal filters.
- [x] NPC quest giver presents multiple catalog requests and supports selection without losing legacy single-quest compatibility.
- [x] Quest acceptance rejects duplicate claims even when migrated save data has no progress entry.
- [x] Headless tests cover catalog lookup, journal listing, NPC quest selection and sequential quest turn-in.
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
- [x] Quest definitions support prerequisite IDs and reject self/duplicate/empty prerequisites.
- [x] Successor quests remain locked until all prerequisite quest rewards are claimed.
- [x] Quest Journal and NPC dialogue reflect prerequisite lock state.
- [x] Reusable world inspectable props emit quest interact events through the shared E interaction controller.
- [x] Opening scene includes a provisional damaged waymarker; one-time-per-instance interaction is tested.
- [x] Headless tests cover quest-chain lock, turn-in unlock and save/load persistence.
- [ ] Runtime validation in a Windows Godot 4.8 graphical build.

## Quest prototype scope note
- First Hunt is currently a technical example, not locked narrative canon.
- Its provisional objective is to defeat one Ashen Husk (defeat_enemy / ashen_husk).
- Successful item pickups can advance collect_item objectives; future NPC/world interactions can use the generic interact event type.
- The tracker stores a snapshot of objective metadata and counters in the save, so existing saves do not depend on reloading changed objective resource definitions.
- Rewards are only claimed after all objective counters reach their required values. Duplicate event bursts and duplicate reward claims do not add progress or rewards after completion.

## Current limitations
- Character visuals and combat feedback remain greybox; final PixelLab pixel art is not integrated.
- Quest Journal, objective HUD, proximity-based NPC quest giver, multi-quest catalog selection, dialogue hand-in and reusable dialogue branching are implemented as greybox systems. The prototype catalog is not the final Chapter 01 quest list; final NPC/story content remains future work.
- The dialogue branch framework, NPC relationship service, independent faction influence service and persistent world-state consequence framework are implemented, but First Hunt has no authored choices yet; actual NPC arcs, faction identities, doctrines, world routes and narrative consequences await story review.
- World inspectable props store one-time interaction IDs per player in save schema v6. Use unique stable target IDs for one-count investigation clues.
- Chapter 01 route, NPC role briefs, dialogue samples and quest sequence are documented as a proposal in docs/narrative/CHAPTER_01_ASHES_THAT_REMEMBER.md. Nothing new in that document is locked canon.
- Chapter 01 implementation blueprint in docs/narrative/CHAPTER_01_IMPLEMENTATION_BLUEPRINT.md translates the proposal into a quest dependency graph, stable ID plan, consequence matrix, engineering gaps, production gates and acceptance tests. It remains a proposal, not locked canon.
- Companion arcs, bosses, crafting and advanced world simulation remain future milestones.
- Windows graphical runtime, collision tuning, animation quality and save recovery still require validation.
- Freeze World remains in effect: no simulation advances while the application is closed.

## Next implementation priorities
1. Review and approve/revise the Chapter 01 narrative proposal and implementation blueprint before locking dialogue or NPC identities.
2. Implement pre-acceptance NPC dialogue, explicit Accept / Later / Leave actions, terminal dialogue handling and safe NPC interaction events.
3. Replace technical prototype quests with approved Chapter 01 sequence Resources and connect prerequisites to final NPC placement.
4. Author reviewed Chapter 01 choices against the NPC, faction and world-state consequence services; keep all placeholder IDs and outcomes provisional until story approval.
5. Validate the integrated vertical slice in a Windows Godot 4.8 build.


## NPC meeting world events

- A deliberate conversation with a QuestGiver records the stable world-interaction ID `npc:<npc_id>` once, using the existing persistent interaction ledger.
- Each deliberate conversation emits the generic quest event `interact` with target `npc:<npc_id>`. This allows objectives accepted after an NPC was first met to react to a later conversation.
- Quest objective counters remain capped by the existing event progression service; this does not add story-specific dialogue or relationship effects.
- Automated coverage verifies the interaction ledger is persisted and repeated conversations do not duplicate its stable meeting record.
- This is a foundation only. Pre-acceptance branching dialogue and its persistent choice history remain the next dialogue-system milestone.


## Pre-acceptance NPC dialogue foundation

- QuestGivers can optionally author a validated branching conversation that appears before an available quest is accepted.
- Reuses the existing dialogue node and choice Resources, including one-time NPC relationship, faction influence, world-state, and local consequence effects.
- Adds persistent `NPCDialogueProgressService` state keyed by stable NPC ID: current node, choice history, local flags, and completion.
- Player choices are recorded once; stale or repeated choices are rejected before effects are applied.
- The player can choose Accept only after reaching a terminal conversation node, or choose Later / Leave without accepting the quest or receiving a penalty.
- NPCs without configured intro dialogue retain the existing acceptance flow. Quest prerequisites continue to gate acceptance.
- Save schema advances to v10; older saves default to empty NPC dialogue history while preserving prior data.
- Automated test covers pre-acceptance flow, Later, branch progression, relationship/world effects, duplicate-choice protection, save/load, and v9 migration.
- No Chapter 01 narrative dialogue or canon was added.


## Chapter 01 content validation foundation

- Added a data-only Chapter 01 content manifest template with no approved story entries.
- Added a reusable validator for stable IDs and cross-references among NPCs, quests, objectives, dialogue graphs, world targets, enemies, items, factions and world flags.
- Validator detects missing references, duplicate IDs, invalid objective event targets, broken dialogue destinations and cyclic quest prerequisites.
- Added automated fixtures for valid content, broken references, duplicate IDs, prerequisite cycles and the empty production template.
- Added the validation test to Godot 4.8 CI.
- This is an authoring/QA foundation only; no new NPC, quest, dialogue, faction or story canon is approved.
