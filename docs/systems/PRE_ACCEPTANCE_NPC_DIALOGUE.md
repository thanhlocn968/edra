# Pre-Acceptance NPC Dialogue Foundation

## Purpose

Allow a QuestGiver to present a data-driven branching conversation before the player accepts an available quest. This is a reusable system foundation; it does not author or lock Chapter 01 narrative canon.

## Authoring

Each `QuestGiver` may optionally assign an ordered `pre_acceptance_dialogue` array of `QuestDialogueNodeDefinition` Resources.

- The first node is the entry node.
- Node IDs must be non-empty and unique.
- Each node must have valid unique choices.
- Every non-empty choice destination must reference a node in the same array.
- An empty destination ends the conversation immediately.
- A destination node with no choices is a terminal node and enables the quest decision.
- A QuestGiver without configured pre-acceptance dialogue retains the existing immediate quest-acceptance flow.

The existing `QuestDialogueChoiceDefinition` resource is reused. Its relationship, faction influence, world-state, and dialogue-local consequence fields are applied only after a valid choice is recorded.

## Player flow

1. Interact with an NPC.
2. If an available quest has configured pre-acceptance dialogue, show its current node before acceptance.
3. Choices advance the saved conversation and apply their effects once.
4. At a terminal node, the player may Accept the selected quest, choose Later, or Leave.
5. Later and Leave close the panel without accepting the quest or applying a penalty.
6. A locked quest remains locked by the existing prerequisite gate.
7. Multi-quest selection remains available; the NPC's pre-acceptance conversation is keyed by NPC ID and is not replayed after completion.

## Persistence and safety

- `NPCDialogueProgressService` stores current node, choice history, local consequence flags, and completion state by stable NPC ID.
- State contains JSON-safe values and is stored in `GameState.npc_dialogue_progress`.
- Save schema advances from v9 to v10. Older saves migrate with an empty NPC dialogue map while preserving existing quest, relationship, faction, interaction, and world-state data.
- Each node can be chosen only once in a conversation history. A duplicate or stale choice is rejected before effects are applied.
- Invalid dialogue graphs are rejected before the conversation opens.
- Existing no-dialogue NPC behavior is unchanged.

## Out of scope

No Chapter 01 dialogue text, NPC identity, faction doctrine, relationship magnitude, quest reward, or world-canon decision is approved by this system foundation.
