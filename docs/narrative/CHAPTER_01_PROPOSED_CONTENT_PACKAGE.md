# Chapter 01 — Proposed Story Content Package

**Status:** PROPOSED / NOT CANON / NOT LOADED AT RUNTIME  
**Data:** `data/chapter_01/proposals/ashes_that_remember_proposal.json`  
**Production manifest:** `data/chapter_01/content_manifest.json` (intentionally empty)

## What this package contains

This is the first complete structured content draft for the Chapter 01 vertical slice. It turns the earlier narrative proposal into stable, machine-checkable records without promoting the material to canon.

- Two proposed NPCs: the Scout (`ch01.scout`) and the Pilgrim (`ch01.pilgrim`).
- Five proposed main quests in a strict prerequisite chain.
- Dialogue graph for first contact, post-hunt response, Pilgrim introduction and the chapter's three-way decision.
- Story-fact registry and per-NPC knowledge boundaries.
- World-target registry for the damaged waymarker, echo site and three inscription traces.
- Five proposed world-event records, covering NPC meeting, inspectable discoveries, enemy defeat and quest completion.
- Vietnamese and English localization source strings, with CI-enforced coverage for NPC role/motivation, quest titles/summaries, objective titles/descriptions, dialogue lines and choice labels.

## Proposed chapter route

1. `ch01_ashes_that_remember` — inspect the damaged waymarker.
2. `ashen_wastes_first_hunt` — defeat an Ashen Husk and report back.
3. `ch01_voice_beneath_cinders` — investigate the echo site.
4. `ch01_missing_inscription` — inspect three traces and speak with the Pilgrim.
5. `ch01_witness_burden` — hear the competing interpretations and choose whether to disclose, conceal or defer the fragment.

Each quest after the first depends on the previous quest's reward claim, matching the current quest prerequisite runtime contract. Rewards and dialogue outcomes are placeholders for balance review.

## Narrative and knowledge boundaries

- The Scout knows the local threat and the damaged waymarker; the Scout does not explain the origin of Resonance.
- The Pilgrim knows the inscription is missing and is searching for a record; the Pilgrim cannot identify the erased speaker.
- The Echo remains an incomplete sensory fragment, not an omniscient narrator.
- The three-way decision changes immediate trust and stores a discrete disposition. It does not determine a faction, ending or permanent route lockout.

## Validation and safety boundary

The Godot test loads this proposal as JSON and checks:
- JSON syntax and required content status.
- Every NPC, quest and world event is still marked `PROPOSED`.
- Stable IDs, objective targets, quest prerequisites, dialogue destinations and effect references.
- Story-fact registry and whether a dialogue speaker knows every fact required by their lines.
- Required locale catalog coverage and duplicate dialogue choice IDs.
- Five-quest sequence and all three decision outcomes.

This file is deliberately stored under `proposals/`, not in the production manifest. The production runtime is not pointed at it; only the opt-in proposal preview loads it. The production manifest remains empty until the story owner approves the proposed material and a separate integration PR is authorized.

## Next production tasks

1. Complete the remaining dialogue beats and optional response coverage.
2. Convert the approved source strings into the game's localization pipeline.
3. Connect only approved quest records to the existing runtime QuestCatalog.
4. Build the Scout, Pilgrim, waymarker, inscription traces and echo-site art briefs for PixelLab.
5. Use `docs/production/CHAPTER_01_PIXEL_LAB_ASSET_HANDOFF.md` to create the Scout, Pilgrim, Ashen Wastes modular kit and Ashen Husk consistency assets.
6. Use `docs/level_design/CHAPTER_01_ASHEN_WASTES_BLOCKOUT.md` to greybox the nine-beat route before art integration.
7. Integrate the route with actual world scenes, then verify save/load and all branches in CI and a Windows graphical build.
