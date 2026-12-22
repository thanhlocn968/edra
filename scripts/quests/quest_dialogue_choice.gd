extends Resource
class_name QuestDialogueChoiceDefinition

@export var choice_id: StringName
@export var display_text: String = ""
@export var next_node_id: StringName
## JSON-safe values keyed by stable consequence flag IDs.
@export var consequence_flags: Dictionary = {}
## Integer relationship deltas keyed by stable NPC IDs. Applied once when this choice is recorded.
@export var relationship_changes: Dictionary = {}
## Integer independent diplomatic influence deltas keyed by stable faction IDs.
@export var faction_influence_changes: Dictionary = {}
## Persistent world facts changed by this choice. Values must be JSON-safe scalars.
@export var world_state_changes: Dictionary = {}

func is_valid() -> bool:
	return not choice_id.is_empty() and not display_text.strip_edges().is_empty()
