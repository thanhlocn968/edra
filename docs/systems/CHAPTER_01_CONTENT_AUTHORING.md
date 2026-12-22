# Chapter 01 Content Authoring & Validation Contract

**Status:** TECHNICAL FOUNDATION / CONTENT NOT YET APPROVED  
**Manifest:** `data/chapter_01/content_manifest.json`  
**Validators:** `scripts/narrative/chapter_content_validator.gd`, `scripts/narrative/chapter_content_authoring_validator.gd`

## Purpose

Keep Chapter 01 authored content data-driven and validate references before it is imported into Godot scenes. The manifest is a registry for stable content IDs and cross-references; it is not a second quest runtime and does not replace the existing quest, dialogue, relationship, faction, or world-state services.

The production manifest remains deliberately empty. No proposed NPC, quest, dialogue, world event, or consequence is silently promoted to canon by this technical package.

## Authoring records

An authored NPC record carries:
- Stable `npc_id` and `content_status` (`PROPOSED` or `APPROVED`).
- Localization keys for `role_key` and `motivation_key`.
- `appearance_ref` pointing to an external art/character specification.
- `known_fact_ids` and `relationship_hook_ids`.
- Optional quest links and dialogue graph.

An authored quest record carries:
- Stable `quest_id`, `content_status`, and `quest_type` (`main` or `side`).
- `narrative_summary_key`, optional `giver_npc_id` and `turn_in_npc_id`.
- Existing prerequisite, objective, reward, and dialogue fields supported by the runtime loader.

Dialogue nodes use stable `node_id`, `speaker_npc_id`, `text_key`, optional `required_fact_ids` and `revealed_fact_ids`, plus choices with stable `choice_id` and `text_key`. Empty `next_node_id` remains a terminal choice under the runtime contract.

World-event authoring records use stable `event_id`, `content_status`, `trigger_type`, `target_type`, `target_id`, and optional fact requirements/revelations. The opt-in preview executes `interact`, `defeat_enemy`, and `quest_completed` triggers for the supported NPC, world-target, enemy and quest targets.

## Validation

The runtime manifest validator checks schema shape, stable IDs, quest/objective/dialogue references, prerequisite cycles, event targets and world/faction/NPC references.

The authoring validator additionally checks:
- NPC profile metadata and content status.
- Quest type, narrative summary localization key, and giver/turn-in NPC links.
- Dialogue speaker references and localization keys.
- Story-fact references used by dialogue and world events.
- World-event IDs, trigger types, target types and target references.

The authoring validator checks that fact IDs exist and that a speaker knows every fact required by their lines. Runtime story facts are stored per player in save schema v12, alongside one-shot triggered world event IDs. NPC dialogue nodes are blocked until their required facts exist and reveal their authored facts when displayed; inspectable world targets can reveal facts as well. WorldEventService executes authored NPC/world-target interactions, enemy defeats and quest completions, checks required facts, reveals authored facts and persists each event ID exactly once. Timed, regional, faction and offline triggers remain future work.

## Authoring rules

- IDs are stable save/content keys; never reuse an ID for a different entity.
- Display text is stored through localization keys, not embedded as production dialogue prose.
- Art references point to external approved art specifications; this package does not generate images.
- Keep every new story record marked `PROPOSED` until separately reviewed.
- Never invent or lock a currency name, character biography, faction motive, or plot outcome as part of a technical implementation.
- Do not rename shipped IDs without a migration plan.

## Runtime boundary

`ChapterContentLoader.build_quest_catalog(manifest, locale)` converts validated quest data into existing runtime Resources. `build_npc_dialogue(npc_entry, localization, locale)` resolves NPC `text_key` and choice `text_key`, quest `display_name_key` / `narrative_summary_key`, and objective `title_key` / `description_key` into the existing Resource fields while preserving stable IDs and consequence dictionaries. Locale resolution uses the requested locale, then English, then an explicit fallback/key for diagnostics. This loader is a conversion utility; it does not activate proposal files or approve story canon. The authoring validator is a pre-production quality gate only. Timed, regional, faction and offline world-event triggers and broader NPC knowledge metadata remain future work; supported event triggers are executed only by the opt-in preview. The Chapter 01 proposal remains outside the production manifest and is loaded only by its opt-in preview scene and headless validation tests.

## Save compatibility

Save schema v12 adds deduplicated `story_fact_ids` and `world_event_ids` lists. Existing v1–v11 saves migrate with an empty triggered-event list; v1–v10 saves also start with an empty fact registry. Existing quest, inventory, equipment, relationship, faction, world-state and NPC dialogue data remain preserved by their migration paths.

## CI

Godot 4.8 imports the project and runs runtime, authoring, preview, story-fact and save-migration tests.
