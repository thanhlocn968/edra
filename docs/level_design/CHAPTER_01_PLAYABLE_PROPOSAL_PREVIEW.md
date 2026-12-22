# Chapter 01 — Playable Proposal Preview

**Status:** Opt-in preview of PROPOSED content. Not canon and not the production main scene.

## Launch

Open `res://scenes/chapter_01_proposal_preview.tscn` in Godot 4.8 and run the scene (F6). The project's configured main scene remains `res://scenes/main.tscn`.

The preview bootstraps only when the proposal JSON has `content_status = PROPOSED_NOT_RUNTIME` and passes `ChapterContentValidator`. If validation fails, it reports an error and refuses to bind the content.

## What is connected

- Existing Kael, Ashen Husk combat prototype, HUD, inventory, save manager and interaction controller.
- Scout with the three proposed Scout quests and the five-node first-contact conversation.
- Pilgrim with the two proposed Pilgrim quests, first-contact conversation and the final three-way witness decision on the fifth quest.
- Six inspectable targets: the damaged waymarker, echo site, three inscription traces and memory-bearing fragment.
- The Quest Journal is supplied the five-quest preview catalog. The preview uses a separate user:// save, backup and temporary file so it cannot overwrite the production game's save.
- Vietnamese is selected when the operating-system locale is Vietnamese; otherwise English is used. Quest titles, summaries, objective titles/descriptions and dialogue lines/choices resolve from the selected locale.
- If the Ashen Husk is defeated before the First Hunt quest becomes active, the preview restores one encounter when that quest is accepted. This prevents an early prototype kill from soft-locking the proposed chain.

## Controls

- A / D or Left / Right: move.
- Space: jump.
- E: talk / inspect.
- J: quest journal.
- I: inventory.
- Q: heavy strike.
- Shift: dodge.
- Hold C: guard.

## Known limitations

- NPCs and interactive props remain greybox silhouettes, but the preview now uses a layered Ashen Wastes ruin backdrop instead of the flat prototype background. Final pixel assets still need to be generated and reviewed through the PixelLab handoff and prompt pack.
- This is a scene-level preview, not an approved Chapter 01 production integration.
- The preview persists story facts and enforces dialogue prerequisites/revelations. It also executes authored one-shot NPC meeting, inspectable-target, enemy-defeat and quest-completion events, persisting event IDs so they cannot be applied repeatedly. A general scheduler for timed, faction, regional or offline triggers is not implemented yet.
- The prototype enemy remains the existing Ashen Husk implementation.
- No final story canon is approved by launching this preview.
- The preview scene does not replace the main scene and should not be merged into production without narrative and gameplay review.
