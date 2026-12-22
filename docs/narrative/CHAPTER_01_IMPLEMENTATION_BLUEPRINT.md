# ELYNDRA — CHAPTER 01 IMPLEMENTATION BLUEPRINT
## Ashes That Remember · Vertical Slice Production Contract v0.2

**Status:** IMPLEMENTATION PROPOSAL — NOT LOCKED CANON  
**Parent narrative proposal:** `docs/narrative/CHAPTER_01_ASHES_THAT_REMEMBER.md`  
**Target engine:** Godot 4.8 · GDScript · offline single-player  
**Player:** Kael Varyn · **Opening region:** Ashen Wastes

> This blueprint translates the existing Chapter 01 proposal into a production contract. It does not approve the proposed NPC identities, item, dialogue, plot events, quest titles or outcomes as canon. All IDs and values below are provisional implementation keys.

---

## 1. Slice objective and player promise

The first chapter slice should prove one coherent loop:

**Explore → meet a wary survivor → survive a threat → investigate an echo → compare testimony → make a consequential but non-final choice.**

The player should finish the slice understanding:
- Kael is capable of surviving danger, but is not yet powerful.
- An echo is incomplete evidence, not a reliable narrator.
- NPCs have independent motives and remember what Kael actually did.
- A choice can alter trust and access without instantly deciding the entire world or ending.

Target playtime remains the parent proposal's planning estimate of 35–55 minutes. This is not a shipping guarantee.

## 2. Chapter flow and quest dependency graph

Quest IDs are proposed stable keys. The current First Hunt and waymarker resources are greybox prototypes; do not silently rename or promote them to final content.

```mermaid
flowchart TD
    A[Wake in Ashen Wastes] --> B[Inspect damaged waymarker]
    B --> C[Meet Scout / first contact]
    C --> D[First Hunt: defeat Ashen Husk]
    D --> E[Return to Scout / hear first echo]
    E --> F[A Voice Beneath the Cinders]
    F --> G[The Missing Inscription]
    G --> H[Meet Pilgrim / compare testimony]
    H --> I[The Witness's Burden]
    I --> J{Fragment decision}
    J --> K[Disclose]
    J --> L[Conceal]
    J --> M[Defer]
    K --> N[Chapter hook]
    L --> N
    M --> N
```

### Proposed quest catalog

| Sequence | Proposed ID | Gate | Required event(s) | Completion handoff |
|---|---|---|---|---|
| 01 | `ch01_ashes_that_remember` | Chapter start | `interact:damaged_waymarker` | Scout becomes the first contact |
| 02 | `ashen_wastes_first_hunt` | First contact | `defeat_enemy:ashen_husk` | Return to Scout; claim modest reward |
| 03 | `ch01_voice_beneath_cinders` | First Hunt reward claimed | `interact:echo_site` | Trigger a short, non-expository echo |
| 04 | `ch01_missing_inscription` | Voice quest reward claimed | `interact:inscription_trace_a`, `_b`, `_c`; meet Pilgrim | Compare evidence, not conclusions |
| 05 | `ch01_witness_burden` | Missing Inscription reward claimed | Complete one decision node | Record disposition and close slice |

**Important:** The existing prerequisite service unlocks quests when prerequisite rewards are claimed. Therefore each handoff must clearly tell the player when a task is complete and when a reward still needs to be claimed. Do not create hidden prerequisites based only on opening a journal or talking once.

### Optional content boundaries
- Optional observations may add context, a journal note or a small non-progression reward.
- Optional observations must not be required for the main chain unless the journal states that requirement.
- Missing the Pilgrim must not soft-lock the slice. The fallback should be a discoverable record or a later return opportunity, not an invisible auto-completion.
- No optional branch may permanently remove the main story route in Chapter 01.

## 3. Quest acceptance and handoff contract

For every quest:
1. The NPC explains the immediate practical reason for the request.
2. The player can accept, decline for now, or leave.
3. Declining does not create quest progress, award rewards or apply relationship penalties by default.
4. Accepting creates exactly one active quest record.
5. Objectives advance only from matching stable event and target IDs.
6. Completion and reward claim remain separate states.
7. A reward can be claimed once only.
8. Saving and loading at any transition preserves the same state and does not replay consequences.

**Existing implementation gap:** the current NPC controller's available-quest view shows a greeting, description and acceptance action; authored choice nodes are rendered for an active quest. It does not yet provide a general pre-acceptance dialogue tree with explicit Accept / Later / Leave responses. This is a required technical task before the first-contact choices in the parent narrative can be authored faithfully.

**Second implementation gap:** interacting with a QuestGiver currently opens its quest UI but does not emit a general `interact:<npc_id>` quest event. Add this only when a Chapter 01 objective actually needs to track meeting an NPC; do not make all conversations advance every quest.

## 4. Stable ID proposal

Use namespaced IDs so future chapters and mods do not collide.

### NPC IDs
- `ch01.scout` — proposed Scout role.
- `ch01.pilgrim` — proposed Pilgrim role.

### World targets
- `ch01.damaged_waymarker`
- `ch01.echo_site`
- `ch01.inscription_trace_a`
- `ch01.inscription_trace_b`
- `ch01.inscription_trace_c`

### Quest IDs
- `ch01_ashes_that_remember`
- `ashen_wastes_first_hunt`
- `ch01_voice_beneath_cinders`
- `ch01_missing_inscription`
- `ch01_witness_burden`

These are content keys, not names that must appear in the UI. Once shipped in a save, do not casually rename them; use migration aliases if a shipped ID ever must change.

## 5. Choice and consequence matrix

All values below are balance placeholders. The final story review must approve the meaning and magnitude before resources are authored.

### First contact — Scout
The first impression should change the tone of the Scout's response, not lock the player out of First Hunt.

| Player intent | Proposed discrete flag | Proposed relationship effect | Gameplay effect |
|---|---|---:|---|
| Assert capability | `ch01.scout.first_impression = confident` | Scout +2 | Response acknowledges confidence; quest remains available |
| Ask what happened | `... = curious` | Scout +1 | Response offers a cautious observation; quest remains available |
| Refuse obligation | `... = guarded` | Scout -1 | Response clarifies the request is practical, not a demand; quest remains available |

The relationship deltas are intentionally small. They are not a morality score and should not outweigh later witnessed actions.

### The Witness's Burden — three-way decision

| Choice | Persistent world flag | NPC relationship effect | Immediate consequence |
|---|---|---|---|
| Disclose fragment | `ch01.fragment.disposition = disclosed` | Pilgrim +12, Scout -8 | Pilgrim agrees to preserve a record; Scout becomes more guarded |
| Conceal fragment | `ch01.fragment.disposition = concealed` | Scout +12, Pilgrim -8 | Scout helps secure the fragment; Pilgrim questions Kael's reliability |
| Defer decision | `ch01.fragment.disposition = deferred` | No immediate delta | Both acknowledge the decision is unresolved; a later scene can reopen it |

These changes are a proposed starting balance only. No faction influence is granted in this chapter until a faction's presence, interest and ability to notice the act are narratively justified.

### Consequence timing
- Apply an outcome once, after the selected choice has been validated.
- Store the disposition as a world-state flag; use the NPC relationship service for numerical trust.
- Do not duplicate the same information in several unrelated quest flags.
- Reactions must depend on what the NPC witnessed or was credibly told.
- A relationship threshold should not silently change the disposition flag the player chose.
- No single Chapter 01 decision may set a final ending, permanent faction allegiance or irreversible main-quest lockout.

## 6. Dialogue authoring contract

Dialogue should be authored as stable IDs plus source text, never embedded directly into UI scripts.

Proposed dialogue node keys:
- `ch01.scout.first_contact`
- `ch01.scout.after_hunt`
- `ch01.echo.first_fragment`
- `ch01.pilgrim.first_contact`
- `ch01.witness_burden.decision`
- `ch01.chapter_hook`

Every node must specify:
- speaker ID and display key;
- line(s) and localization key(s);
- player choices and their intent;
- next node ID or explicit terminal node;
- relationship, faction and world-state effects, if any;
- knowledge boundary: what the speaker knows, suspects and cannot know;
- repeat policy and the condition for revisiting the node.

**Knowledge boundary rule:** The Scout cannot explain the origin of Resonance. The Pilgrim cannot identify the erased speaker from incomplete evidence. The Echo cannot provide omniscient exposition. These are constraints from the proposal, not a new cosmological explanation.

## 7. Existing systems to reuse

| Existing system | Chapter 01 use |
|---|---|
| QuestCatalog / QuestDefinition | Data-driven chapter quest list and prerequisites |
| QuestObjectiveDefinition | Stable event + target objectives |
| QuestProgressService | Acceptance, progress, dialogue choices and one-time completion |
| NPCRelationshipService | Per-NPC trust score and disposition |
| FactionInfluenceService | Reserved; only use if a justified faction consequence is approved |
| WorldStateService | Fragment disposition and persistent world facts |
| QuestWorldInteractable | Waymarker, echo site and inscription traces |
| Quest Journal / objective HUD | Explain current goal, counters, prerequisite and reward-claim state |
| Save schema v9 | Preserve quest, relationship, faction and world consequences |

Do not add a second parallel quest or consequence system for Chapter 01.

## 8. Required engineering work before content lock

1. Add pre-acceptance dialogue support with explicit Accept / Later / Leave controls.
2. Add a safe NPC interaction event hook with stable `npc_id`; emit only when an accepted quest objective listens for it.
3. Support terminal dialogue nodes cleanly. A terminal node must not leave the player in a blank panel or allow a choice to be replayed.
4. Add a chapter-state summary/read model for UI and tests; derive it from saved quest/world state rather than maintaining contradictory duplicate state.
5. Add localization-ready dialogue data Resources or equivalent data files. Keep display text out of controller code.
6. Add validation that every choice destination exists or is explicitly terminal, all effect IDs are non-empty, and values are save-safe.
7. Add content tests for the complete five-quest prerequisite chain and all three final decisions.

## 9. Acceptance test plan

### Quest chain
- New save starts with only the first chapter task available.
- Waymarker inspection advances only the matching objective.
- First Hunt remains unavailable until its intended handoff.
- Defeating an Ashen Husk advances the active matching objective and no unrelated quest.
- A quest is not unlocked until its prerequisite reward is claimed.
- Save/load works before and after completion but before reward claim.
- Claiming a reward twice never duplicates XP or items.

### NPC and dialogue
- First contact can be left without accepting the quest.
- Later returning to the NPC offers the same available quest.
- Accept / Later / Leave never accidentally create progress or penalties.
- Each valid dialogue node can be selected only once per intended visit policy.
- Invalid choice IDs, invalid next-node IDs and unknown NPC IDs are rejected safely.
- NPC relationship changes apply exactly once and persist after reload.
- NPC reactions never reference an event they did not witness.

### Three-way decision
- Disclose, Conceal and Defer each write exactly one disposition.
- Each path applies only its configured relationship effects.
- Reloading after the choice does not replay the effect.
- All three paths rejoin the same chapter-hook route.
- The player can continue the main story from every path.
- No faction membership or ending is assigned by this decision.

### World interaction
- Each clue has a unique stable target ID.
- One-time clues cannot be farmed after reload.
- Optional clues do not block the main quest.
- Gated props display a clear reason or remain undiscoverable until the relevant flag is set; never create invisible mandatory blockers.

## 10. Art and audio handoff (proposal only)

PixelLab production should begin only after the roles and silhouettes are approved.

- Scout: practical survival silhouette; readable at gameplay scale; no final name or biography implied by the greybox.
- Pilgrim: distinct silhouette and posture; avoid defaulting to generic robed-mystic clichés.
- Waymarker: damaged stone/iron landmark with a clearly readable missing inscription area.
- Inscription traces: separate environmental clue props, not three identical collectible icons.
- Echo Fragment: do not finalize its shape, color or icon until the story's memory rules and narrative function are reviewed.
- Echo event: brief interruption with restrained distortion; restore player control quickly. No bright mastered-spell presentation.
- Audio: wind, grit, cloth, distant metal resonance and a fragmented voice texture; no voice acting requirement.

## 11. Production gates

| Gate | Deliverable | Exit condition |
|---|---|---|
| A — Narrative review | Approve/revise roles, quest route, central question and three-way decision | Story owner explicitly approves; proposal remains provisional until then |
| B — Technical readiness | Pre-acceptance dialogue, NPC event hook, terminal node support, validation tests | Godot 4.8 CI passes |
| C — Content authoring | Final quest and dialogue Resources with localization keys | No placeholder IDs or unreviewed effects remain |
| D — Art production | Approved character/prop briefs and PixelLab exports | Consistent silhouettes, palette and pixel scale |
| E — Vertical-slice QA | Integrated playable route and save/load coverage | Headless CI plus Windows graphical validation |

## 12. Canon boundary

This blueprint does not confirm:
- Scout or Pilgrim as final identities or permanent cast;
- Echo Fragment as a final item;
- any dialogue line as final;
- the exact Ashen Wastes geography or faction ownership;
- the identity or motive behind the erased history;
- any Firstborn, realm or Resonance explanation;
- any ending or long-term faction alignment.

The only confirmed foundations used are the established project identity, Kael Varyn, Ashen Wastes, erased-history echoes, Resonance Without Origin and the existing cosmological vocabulary. Everything newly authored here remains proposal until explicitly approved.
