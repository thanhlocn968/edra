# Chapter 01 — Ashes That Remember

Version 0.1.0. This is a detailed playable-story proposal built from confirmed opening facts: Kael Varyn, the Ashen Wastes, his initial weakness, erased-history echoes, and Resonance Without Origin. Chapter title, NPCs, settlement name, events, and quest outcomes are PROPOSED pending owner review.

## Chapter promise

A vulnerable survivor tries to secure one more day of safety in the Ashen Wastes. A routine salvage run reveals a memory that no living witness remembers. Kael survives not because he is already powerful, but because he notices a pattern others cannot hear.

## Player-facing goals

1. Learn movement, interaction, exploration, and the auto-combat strategy interface naturally.
2. Meet the first local community and understand its immediate survival problem.
3. Encounter an enemy that behaves strangely around an erased trace.
4. Experience the first controlled manifestation of Resonance Without Origin.
5. Make one low-stakes but meaningful choice that establishes how Kael treats other people's memories.
6. End with a concrete lead pointing beyond the opening settlement.

## Opening sequence

### Scene 01 — The sound beneath the ash

**Location:** a wind-scoured path on the edge of the Ashen Wastes.

Kael wakes after a dangerous night. The environment tells the story: abandoned supply sledges, a snapped warning bell, footprints that stop at a patch of undisturbed ash. There is no opening lore lecture.

**Visual/audio direction:** sparse wind, distant metal strain, muted palette, a faint second rhythm under ambient sound. The echo should be perceptible but not yet explained.

**Dialogue — Kael (internal, proposed):**
- "The wind changed."
- "No. Something stopped moving."

The player learns basic movement and interaction. A small hostile creature forces the first combat encounter. Kael's strategy is deliberately limited: the player can choose a cautious or aggressive opening behavior, but the encounter remains survivable.

### Scene 02 — A settlement that counts every breath

**Location:** temporary Ashen Wastes settlement; official name TBD.

The settlement has a practical problem: its water or heat supply is failing after a salvage route became unsafe. Keep the crisis human-scale. Residents disagree over whether to risk another expedition.

**NPC roles (names TBD):**
- Settlement quartermaster: prioritizes rationing and predictable risk.
- Salvage scout: knows the route and hides how badly the last attempt went.
- Wounded resident: provides a personal stake without becoming a quest marker with no agency.

**Dialogue — Quartermaster (proposed):**
- "We do not have enough to be generous. We barely have enough to be correct."
- "Bring back what the route still owes us. Do not bring back another body."

**Dialogue — Scout (proposed):**
- "I heard the warning bell after I had already buried it."
- "You can call that fear. I call it a reason not to go alone."

Kael accepts a salvage task because the settlement's survival and his own next meal are linked.

## Main quest chain

### Q01-01 — What the Ash Left Behind

**Objective:** reach the abandoned salvage point and recover a working supply component.

**Gameplay:** short side-scrolling route; traversal tutorial; first basic enemy group; interactable debris and one optional environmental clue.

**Clue:** a physical object bears damage inconsistent with the visible scene. The player can inspect it, but its meaning is not yet explained.

**Completion:** recover the supply component and return.

**Reward intent:** basic equipment/material progression, first small currency or crafting resource, settlement access.

### Q01-02 — The Bell That Was Buried

**Objective:** investigate a warning bell that the scout insists was removed before the previous expedition.

**Gameplay:** revisit a nearby branch route; environmental storytelling; enemies cluster around a spot where the sound becomes distorted.

**Resonance beat:** Kael hears a brief sequence: a bell rings, someone says a name, then the sound cuts out. The player sees only fragments, not a full flashback.

**Dialogue — Kael (proposed):**
- "Someone stood here."
- "I can hear the space they left."

**Quest rule:** do not reveal who rang the bell or why. The memory is evidence, not an answer.

### Q01-03 — A Shape Without a Record

**Objective:** survive an encounter with an enemy altered by proximity to the erased trace.

**Gameplay:** first elite enemy or mini-boss. Teach target priority and defensive strategy configuration. The enemy should telegraph attacks clearly; difficulty comes from learning, not hidden rules.

**Narrative reveal:** after the fight, the enemy leaves a residue or mark that resembles the damage on the recovered object. It is not a readable faction symbol.

**Resonance limitation shown:** Kael can perceive a repeating pattern but cannot command it, copy it, or fully understand it. The attempt leaves him disoriented and briefly unable to distinguish his own memory from the echo.

### Q01-04 — What Should Be Remembered

**Objective:** decide what to tell the settlement about the bell and the scout's account.

**Choice A — Tell the quartermaster the full account.**
- Immediate: the settlement suspends salvage trips until the route is checked.
- Delayed hook: some residents accuse Kael of spreading panic; the scout is pressured to explain the earlier expedition.

**Choice B — Share only the practical warning.**
- Immediate: salvage work continues under stricter precautions.
- Delayed hook: the quartermaster trusts Kael's restraint, but the missing witness account remains unresolved.

**Choice C — Keep the echo private.**
- Immediate: Kael avoids a public dispute.
- Delayed hook: a later clue must expose that he withheld evidence; do not make secrecy a consequence-free optimal route.

All choices preserve the main story route. They alter trust, dialogue, and a later quest flag rather than blocking the campaign.

## Closing scene — A second voice

After the settlement's immediate supply crisis is stabilized, Kael hears the same bell pattern far away, in a direction where no bell is visible.

**Dialogue — Kael (proposed):**
- "That sound was not calling for help."
- "It was trying to finish a sentence."

A recovered fragment or damaged record contains a reference to an old route or site. Its proper name remains TBD until the world map and chronology are locked.

**Chapter-end hook:** someone else has been collecting evidence of the same impossible absence.

## Quest flags

| Flag | Set when | Used for |
|---|---|---|
| ch01_bell_echo_seen | Player completes Q01-02 | Later recognition of the sound pattern |
| ch01_elite_residue_recovered | Player completes Q01-03 | Evidence chain and optional research dialogue |
| ch01_truth_shared | Choice A | Settlement trust and later testimony |
| ch01_warning_shared | Choice B | Practical cooperation and scout dialogue |
| ch01_echo_withheld | Choice C | Later accountability scene |

Flags must be saved persistently and validated on load. Missing or invalid flags should fall back to a safe neutral state.

## Character arc movement

Kael moves from "I need to survive" to "there is evidence that reality itself is missing something, and I may be the only one hearing it." He does not yet understand his origin, the Firstborn, the three foundations, or the full meaning of Resonance Without Origin.

## Art and audio handoff

- Opening ash-waste parallax background and a readable path silhouette.
- Small settlement kit: shelter, ration station, warning post, salvage equipment.
- Kael early-game sprite state: tired, guarded, limited combat confidence.
- Basic ashland enemy and one elite variant; no final boss design implied.
- Bell prop with intact and buried/damaged states.
- Echo effect: subtle waveform/afterimage, not a large magical explosion.
- Audio: wind bed, metal bell motif, low-frequency echo layer, restrained combat cues.

## Narrative QA

- Does the player understand the immediate supply problem before hearing cosmology terms?
- Can the player finish the chapter without understanding the echo? Yes; curiosity is the intended result.
- Is Kael still weak after the first Resonance event? Yes.
- Does the elite encounter teach a readable combat rule?
- Do all three choices have a consequence and a future callback?
- Does the chapter avoid confirming Kael's ancestry or the identity of the echo?
- Can optional lore be skipped without breaking the main plot?
- Does every dialogue line sound like a person trying to achieve something, rather than a lore encyclopedia?

## Still unresolved

Settlement name, NPC names, enemy species/name, exact salvage item, exact route geography, the bell's original owner, the historical event behind the echo, and the chapter's final destination.
