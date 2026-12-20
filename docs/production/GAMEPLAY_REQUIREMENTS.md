# Narrative Requirements for Gameplay Systems

Version 0.1.0-foundation. Audience: Godot AI + GitHub Copilot. These are requirements, not claims that systems already exist.

## Quest and story state
- Stable IDs for quests, dialogue nodes, characters, locations, and story flags.
- Quest states: locked, available, active, completed; failed only when intentional.
- Objective progress survives save/load.
- Story flags have one documented meaning and owner.
- One-time rewards/scenes are idempotent.
- Optional branches do not soft-lock the main campaign.
- Story content is data-driven, not long hard-coded strings in controllers.

## Dialogue
- Nodes support speaker, line, conditions, choices, effects, and next-node routing.
- Choice effects are explicit and testable.
- Dialogue can be interrupted/skipped safely where appropriate.
- Re-entry does not repeat irreversible effects.
- Localization keys remain stable when text changes.

## Auto-combat and pacing
- Auto-combat must not remove story-critical targets before required interactions.
- Boss introductions and quest triggers are deterministic and recoverable.
- Player agency remains through exploration, positioning, strategy, equipment, and choices.
- Scenes do not unexpectedly interrupt combat without clear encounter rules.

## Offline simulation
- Offline farming may advance eligible repeatable gameplay systems within configured bounds.
- It must not silently complete main quests, resolve dialogue choices, kill story bosses, grant one-time narrative rewards, or change faction leadership.
- Time-based story events require explicit design and safe handling of clock changes/save recovery.

## Death and The Between
The Between is part of the intended death/recovery loop. Exact metaphysical and gameplay rules remain TBD. Do not invent lore or implement irreversible narrative penalties until owner approval. Explain clearly what is lost and retained.

## Acceptance tests
- Save/load during an active quest restores objectives and flags.
- Re-entering a completed quest area does not duplicate rewards.
- Every dialogue choice routes to a valid node or explicit end.
- Missing optional content does not break the main quest.
- Offline simulation does not progress one-time story content.
- Boss defeat and chapter flags remain consistent after reload.
- No story text references unavailable skills, items, characters, or locations.
