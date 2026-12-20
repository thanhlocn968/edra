# Quest Database

Version 0.1.0-foundation. Quest schema ready; story content is provisional.

## Quest categories
Main, Side, Faction, Character, Discovery, Repeatable, Secret.

## Required quest record
- quest_id: stable unique ID, e.g. Q_C01_M01.
- title and canon status.
- category and chapter_id.
- giver_id and location_id.
- premise and objective_steps.
- prerequisites and completion_conditions.
- failure_or_expiry behavior, if applicable.
- dialogue_ids.
- story_flags_set and story_flags_checked.
- rewards and consequences.
- combat_dependencies and asset_dependencies.
- localization_key and QA_cases.

## Opening quest framework — proposals only

### Q_C01_M01 — Survive the Ashen Wastes
Category: Main. Status: Proposed.
Purpose: teach opening exploration and establish Kael's vulnerable starting state.
Steps: reach a safe route; survive an initial threat; inspect a location containing an unexplained trace.
Narrative delivery: brief environmental clue and one short character exchange; NPC identity TBD.
Proposed flag: c01_survival_route_complete.
Reward: basic progression reward; exact item/amount TBD.
QA: optional discovery is not required; re-entry does not duplicate one-time rewards.

### Q_C01_M02 — An Echo Without a Witness
Category: Main. Status: Proposed.
Purpose: introduce erased-history echoes without explaining their origin.
Steps: detect an anomaly; inspect multiple clues; survive or bypass the encounter guarding the final clue.
Narrative delivery: sensory fragment rather than exposition monologue.
Proposed flag: c01_first_erased_echo_seen.
Reward: story progression; combat/stat reward TBD.
QA: clue order may vary; conclusion remains understandable; no clue is required twice.

### Q_C01_S01 — A Name Left Unspoken
Category: Discovery / Side. Status: Proposed.
Purpose: show personal histories beyond the main plot.
Giver, location, exact steps, identity, and reward: TBD.
Proposed flag: c01_optional_memory_trace_found.

## Implementation contract
The gameplay team implements explicit data; narrative authors supply content and conditions. The quest system should support stable IDs, locked/available/active/completed states, save/load persistence, documented story flags, idempotent rewards, optional objectives, branching outcomes, clear journal text, and safe replay.

Offline simulation must not silently complete story quests or trigger one-time narrative scenes. Repeatable quests must be separated from one-time story progression.

A quest is not implementation-ready until prerequisites, objectives, completion, flags, rewards, dialogue links, and failure/recovery are specified. Release QA must test reload, replay, sequence-breaking, and duplicate rewards.
