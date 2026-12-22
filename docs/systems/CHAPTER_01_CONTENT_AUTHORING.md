# Chapter 01 Content Authoring & Validation Contract

**Status:** TECHNICAL FOUNDATION / CONTENT NOT YET APPROVED  
**Manifest:** `data/chapter_01/content_manifest.json`  
**Validator:** `scripts/narrative/chapter_content_validator.gd`

## Purpose

Keep Chapter 01 authored content data-driven and validate references before it is imported into Godot scenes. The manifest is a registry for stable content IDs and cross-references; it is not a second quest runtime and does not replace QuestDefinition, QuestCatalog, QuestGiver, dialogue Resources, or the existing relationship/faction/world-state services.

The initial manifest is deliberately empty. It does not silently promote prototype Scout/Pilgrim names, quest IDs, proposed outcomes, faction names, or story beats into canon.

## Manifest collections

- `npcs`: objects with `npc_id`, optional `quest_ids`, and optional `dialogue_nodes`.
- `quests`: objects with `quest_id`, optional `prerequisite_quest_ids`, `objectives`, `dialogue_nodes`, and `required_world_flag_ids`.
- `world_targets`: objects with `target_id`, optional `required_world_flag_ids`, and `world_state_change_flag_ids`.
- `enemy_targets`, `item_targets`, `faction_ids`, `world_flag_ids`: arrays of stable string IDs.
- Dialogue nodes use `node_id` and `choices`; choices may reference `next_node_id`, `relationship_changes`, `faction_influence_changes`, and `world_state_changes` (each keyed by stable target ID). An empty destination is terminal.

## Validation guarantees

The validator checks:
1. Required collection types and schema version.
2. Empty or duplicate NPC, quest, objective, dialogue-node, and registry IDs.
3. NPC-to-quest references and quest prerequisite references.
4. Quest prerequisite cycles, including multi-quest cycles.
5. Objective event types and their target registries:
   - `defeat_enemy` → enemy target;
   - `collect_item` → item target;
   - `interact` → world target or NPC ID.
6. Dialogue destinations and referenced NPC, faction, and world-flag IDs.
7. Quest and world-target world-flag references.

It reports errors without modifying the manifest or game state. The validator is intentionally strict about references but does not decide narrative quality, canon, balance, localization completeness, or whether a character knows a particular fact.

## Authoring rules

- IDs are stable save/content keys; display names and localized text are separate.
- Never reuse an ID for a different entity.
- Do not rename shipped IDs without a migration plan.
- Every objective must target a registered entity appropriate to its event type.
- Every prerequisite chain must be acyclic.
- Every dialogue destination must exist in the same graph; empty destination means an intentional terminal choice.
- World-state flag IDs must be registered before use.
- Only include NPC/faction consequence references when the target exists in the manifest.
- Keep prototype/test fixtures inside automated tests, not production content.
- Mark unapproved narrative content as PROPOSED in its authoring source. A technically valid manifest does not equal story approval.

## CI

Godot 4.8 imports the project and runs `tests/test_chapter_content_validation.gd`. The test covers a valid graph, missing quest/objective/dialogue/faction/world-flag references, prerequisite cycles, duplicate IDs, and parsing the empty production template.

## Runtime conversion

`ChapterContentLoader` converts a validated manifest into the existing runtime types:
- `build_quest_catalog(manifest)` returns a typed `QuestCatalog` containing `QuestDefinition`, `QuestObjectiveDefinition`, and dialogue Resources, or `null` if validation fails.
- `build_npc_dialogue(npc_entry)` returns typed `QuestDialogueNodeDefinition` and `QuestDialogueChoiceDefinition` resources for the NPC's pre-acceptance dialogue.

This loader does not instantiate NPC scenes or world interactables. Those remain scene/level-authoring responsibilities. Runtime conversion preserves stable IDs and consequence dictionaries; it does not apply consequences during loading.
