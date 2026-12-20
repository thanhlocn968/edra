# Dialogue Database

Version 0.1.0-foundation. Dialogue standards established; full cast and script TBD.

## Principles
- Keep gameplay dialogue short and purposeful.
- Each line must reveal character, advance a decision, give actionable information, or create atmosphere.
- Avoid explaining lore the player can discover.
- Give each speaker distinct vocabulary, rhythm, confidence, and emotional restraint.
- Use silence and interruption meaningfully.
- Do not make every character speak in riddles.

## Stable ID convention
- D_C01_SCENE_SPEAKER_01 for dialogue nodes.
- CHOICE_C01_SCENE_01 for player choices.
- BARK_LOCATION_NPC_01 for ambient barks.
- LORE_ERA_TOPIC_01 for records and echoes.
- VO_CHARACTER_CONTEXT_01 for voice-over cues if voice acting is planned.

Never reuse retired IDs.

## Dialogue node fields
dialogue_id, speaker_id, context, text, delivery_note, conditions, choices, effects, next_node, localization_key, canon_status.

## Kael voice guide
Kael begins as a survivor, not a lore expert. Early speech should be concrete, observant, guarded, and occasionally blunt. His vocabulary may expand with experience, but he must not become omniscient. Hearing an echo does not mean he understands its full context.

## Tone sample — non-canon placeholder
This exchange tests tone only; it does not establish an NPC or an official opening scene.

Unknown Survivor: “You are still standing. That is more than most manage out here.”
Kael: “I wasn't planning to stop.”
Unknown Survivor: “Then don't follow the voices.”
Kael: “What voices?”
Unknown Survivor: “The ones that remember you.”

## Choice design
Choices should change at least one of: immediate response/relationship, information revealed, quest route, faction standing/access, persistent flag, later scene/reward/character outcome. If purely expressive, mark roleplay-only and still provide a fitting response.

## Localization
Source language and localization targets are not approved yet. Keep each content batch in one source language, avoid formatting embedded in text, and use stable localization keys. Store dialogue as data, not long hard-coded strings in gameplay controllers.
