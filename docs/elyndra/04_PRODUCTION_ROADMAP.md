# ELYNDRA — THE LAST ECLIPSE
## Production Roadmap — Edition 1.0

**Purpose:** Convert the 101-question long-term vision into a feasible production sequence for Godot 4.8, GDScript and Windows PC.

---

## 1. Production rule

The 101 decisions describe the intended destination. They are not a demand to implement every feature in the first playable build.

The project must prove its core experience before expanding simulation complexity.

## 2. Production priorities

### P0 — Protect the project
- Preserve current code and assets.
- Use Git branches for isolated work.
- Never overwrite or delete existing systems without inspection and approval.
- Keep documentation separate from runtime code.
- Test changes in Godot before calling them complete.

### P1 — Make the core fun
- Responsive movement.
- Readable combat.
- Strong Kael animation and silhouette.
- Reliable enemy behavior.
- One multi-phase boss.
- Stable save/load.

### P2 — Deliver a complete first chapter
- Ashen Wastes.
- Opening narrative.
- Small cast of memorable NPCs.
- Main quest and selected side quests.
- One dungeon.
- One boss.
- A meaningful Chapter 1 ending.

### P3 — Expand systems
Add RPG depth, world simulation, economy, research, institutions, politics and other realms in controlled increments.

## 3. Milestones and acceptance gates

### M0 — Design foundation
Deliverables:
- World Bible.
- Canon Register.
- Narrative Master Plan.
- Kael Character Bible.
- Art Bible.
- Initial data architecture.

Acceptance:
- Confirmed facts and proposals are distinguishable.
- No contradictions with locked canon.
- Chapter 1 scope is bounded.

### M1 — Combat prototype
Deliverables:
- Kael controller.
- Movement and traversal.
- Auto/Manual combat switching.
- Initial weapon implementation.
- Enemy state machine.
- Boss phase framework.
- Combat HUD.

Acceptance:
- Controls are responsive.
- Animation locks behave correctly.
- Combat can be repeated without softlocks.
- No unhandled runtime errors in the tested scene.

### M2 — Save and RPG foundation
Deliverables:
- Player stats.
- Inventory.
- Equipment.
- Basic skills.
- Save slots.
- Autosave and backup strategy.

Acceptance:
- Save/load round trip preserves all required state.
- Corrupt or missing save data fails safely.
- Existing saves are not silently overwritten.

### M3 — Chapter 1 vertical slice
Deliverables:
- Ashen Wastes playable route.
- Opening story.
- NPC interactions.
- Quest state.
- Dungeon.
- Boss.
- Chapter conclusion.

Acceptance:
- A new player can complete the chapter.
- Main quest cannot become permanently blocked by ordinary choices.
- Dialogue and quest state survive save/load.
- Art assets meet readability and animation checks.

### M4 — RPG expansion
Deliverables:
- Weapon mastery.
- Equipment evolution.
- Loot.
- Elemental interactions.
- Status effects.
- Crafting.
- Summoning and pact foundation.
- Resonance cost prototype.

Acceptance:
- Each system has a clear player-facing purpose.
- No system introduces unbounded stat inflation.
- Interactions are tested together, not only in isolation.

### M5 — Regional living world
Deliverables:
- NPC schedule prototype.
- Creature ecosystem prototype.
- Faction state.
- Day/night and calendar.
- Regional events.
- World map state.

Acceptance:
- Active, regional and abstract simulation LOD are implemented.
- Freeze World is respected.
- Save/load restores world state coherently.
- Performance remains stable under target test load.

### M6 — Economy and property
Deliverables:
- Physical currency.
- Merchants and regional prices.
- Gathering and processing.
- Profession progression.
- Property ownership.
- Delegated NPC management.

Acceptance:
- No bank/account abstraction is introduced.
- Economy updates are throttled.
- NPC management does not require simulating every NPC every frame.

### M7 — Research and mystery
Deliverables:
- Codex.
- Research records.
- Archives.
- Rituals.
- Alchemy.
- Secret organization and intelligence quest frameworks.

Acceptance:
- Discoveries are tracked.
- Lore is consistent with the canon register.
- Research does not block basic comprehension of the main story.

### M8 — Politics and warfare
Deliverables:
- Faction diplomacy.
- Regional conflict state.
- War logistics abstraction.
- Independent intervention missions.
- World crisis templates.

Acceptance:
- Kael is not forced into army command.
- Warfare updates use abstract simulation outside active areas.
- Player actions have traceable consequences.

### M9 — Realm expansion and endgame
Deliverables:
- The Veil.
- The Abyss.
- Realm societies and threats.
- Cross-realm events.
- Ancient beings.
- New Game+ and layered endings.

Acceptance:
- Each realm has distinct gameplay and visual identity.
- Transitions preserve state reliably.
- Endgame systems do not break earlier save data.

## 4. Technical architecture principles

- Data-driven definitions for items, weapons, enemies, quests, NPCs and factions.
- Modular systems with clear ownership of state.
- Event-driven communication where appropriate.
- Separate simulation state from visual presentation.
- Save schema versioning and migration.
- Simulation LOD for distant actors and regions.
- Throttled updates for economy, NPC schedules and world events.
- Deterministic or reproducible state transitions where practical.
- No network dependency for core gameplay.

## 5. Performance strategy

### Active simulation
Use detailed AI only near the player and for active combatants.

### Regional simulation
Update nearby regions on a timer or event tick, not every frame.

### Abstract simulation
Represent distant settlements, factions and economies with compact values and controlled state transitions.

### Hard limits to define during implementation
- Maximum active enemies.
- Maximum active NPCs.
- Maximum pathfinding requests per tick.
- Maximum world events processed per update.
- Maximum persistent entities per region.
- Save size and save time budgets.

Do not choose arbitrary final numbers before profiling. Establish them through tests on the target Windows hardware.

## 6. Save system requirements

- Multiple manual slots.
- Autosave checkpoints.
- Rotating backups.
- Integrity validation.
- Versioned schema.
- Recovery from incomplete writes.
- Import/export.
- Safe handling of missing or invalid fields.

Test abrupt termination and corrupted save cases.

## 7. Asset pipeline

- Generate or commission assets using the approved Gothic Dark Fantasy Pixel Art direction.
- Review silhouette, scale, palette, contrast and animation consistency.
- Remove backgrounds and adjust colors where required.
- Package approved assets for Godot integration.
- Keep source assets and game-ready exports separate.
- Track asset status: concept, draft, approved, integrated, tested.

AI-generated output is not final until reviewed and integrated.

## 8. Team/tool responsibilities

- **ChatGPT:** Game direction, narrative, lore, character design specifications, prompts, asset review and documentation.
- **Godot AI / GitHub Copilot:** GDScript implementation, refactoring assistance, tests and integration support.
- **Google AI Studio / PixelLab:** Art generation and pixel-art asset workflows.
- **Godot 4.8:** Actual runtime integration, profiling and acceptance testing.
- **GitHub:** Version control, documentation history, branches and review.

No tool should be assumed to have completed work unless its result is visible and verified.

## 9. Risk register

| Risk | Impact | Mitigation |
|---|---|---|
| Scope too large | Project never reaches a polished release | Deliver Chapter 1 before expanding |
| Simulation overhead | Low frame rate and complex bugs | LOD, throttling, profiling |
| Lore contradictions | Weak narrative trust | Canon Register and review gates |
| Save corruption | Loss of player progress | Versioning, backups, integrity checks |
| AI art inconsistency | Character/world visual drift | Art Bible and asset QA |
| Branching narrative explosion | Excessive writing and testing | State-based consequences and controlled convergence |
| Economy exploits | Broken progression | Simulation bounds and economy tests |
| Feature coupling | Changes break unrelated systems | Modular architecture and regression tests |

## 10. Definition of done

A feature is complete only when:
1. Its design is documented.
2. Its data and code are integrated.
3. It works in the target Godot version.
4. It has been tested in the relevant gameplay context.
5. Save/load behavior is validated if stateful.
6. Performance is checked where relevant.
7. Known limitations are recorded.
8. It does not violate confirmed canon or platform constraints.

## 11. Immediate next implementation sequence

1. Inspect the current repository and Godot project before modifying runtime code.
2. Identify current scenes, scripts, assets, branches and known errors.
3. Create a safe development branch for implementation work.
4. Compare current game state against M1 and M2.
5. Produce a gap report with exact file paths and reproducible issues.
6. Fix the highest-impact core gameplay issues first.
7. Begin Chapter 1 vertical-slice production only after the core loop is stable.
