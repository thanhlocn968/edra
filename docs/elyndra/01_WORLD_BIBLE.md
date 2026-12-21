# ELYNDRA — THE LAST ECLIPSE
## World Bible — Initial Edition 1.0

**Status:** Foundation compiled from confirmed design decisions. Unresolved lore is deliberately left open.

---

## 1. World premise

ELYNDRA is a 2D side-scrolling Gothic Dark Fantasy RPG set in a layered world shaped by forgotten history, ancient powers, living civilizations and the consequences of choice.

The player follows **Kael Varyn**, who begins weak in the **Ashen Wastes** and hears echoes of events erased from history. He carries the unexplained phenomenon known as **Resonance Without Origin**.

The world must feel older and larger than the protagonist. Nations, factions, settlements, creatures, institutions and ancient entities have their own motives and histories. They do not exist only to provide quests.

## 2. Creative pillars

1. **A world with buried history:** myths, archives, ruins and contradictory accounts reveal history gradually.
2. **Power with a price:** no ability is limitless; exceptional power can affect memory, Anima, Voluntas, identity and relationships.
3. **Independent characters:** important NPCs and entities have motives, loyalties, fears and agendas.
4. **Consequential choices:** decisions can affect relationships, factions, settlements, quests and endings.
5. **Exploration through discovery:** secrets are interconnected across locations, eras and realms.
6. **Gothic identity:** visual, narrative and audio design share a coherent Gothic Dark Fantasy language.
7. **Playable 2D scope:** all world systems must be implementable and performant in an offline Godot game.

## 3. Protagonist — Kael Varyn

### Confirmed identity
- Name: Kael Varyn.
- Starting region: Ashen Wastes.
- Initial condition: weak; not introduced as an all-powerful hero.
- Narrative trait: hears echoes of erased events.
- Anomalous power: Resonance Without Origin.
- Approved visual direction: Victorian Gothic Trench Coat and sword-cane.
- Gameplay: 2D side-scrolling action RPG.

### Character rules
- Preserve a recognizable silhouette through outfit, equipment and transformation changes.
- Kael can learn multiple weapon types; the player chooses where to invest mastery.
- No fixed character class.
- Kael can use Auto + Manual combat, with locked actions and animations respected.
- Kael is an **Independent Combatant** in warfare, not automatically an army commander.
- Kael can influence diplomacy independently without needing to rule a nation or faction.
- Multiple identities, aliases and titles are possible, each with distinct reputation and consequences.

### Unresolved
Kael's complete biography, exact age, family, former affiliations, formative events and full chronology require a dedicated approved character bible. Do not invent these as established facts.

## 4. Cosmology

### Three foundational principles
- **Vitalis:** life and matter.
- **Voluntas:** will and choice.
- **Anima:** memory and soul.

These principles are foundational metaphysical concepts. Their complete mechanics, limits and relationship to every supernatural discipline remain to be specified.

### Resonance Without Origin
Kael's anomalous Resonance has no known origin within ordinary established rules. It may interact with Vitalis, Voluntas and Anima and may reveal hidden interactions between them.

Design constraints:
- It must have meaningful limits and costs.
- It must not solve every obstacle.
- Its effects should be discovered progressively.
- Its relationship to the erased history is a central mystery, not an early exposition dump.

## 5. The three realms

### 5.1 Elyndra — Material Realm
The material plane of physical places, civilizations, settlements, trade, politics and ecosystems.

**Open design areas:** continents, regions, geography, climate zones, major cities and travel distances.

### 5.2 The Veil — Memory Realm
A realm associated with memory. It must have its own laws, inhabitants, societies, environments and history rather than functioning as a simple visual filter over the Material Realm.

### 5.3 The Abyss — Unwritten Realm
A realm associated with the unwritten and the unknown. Its laws and inhabitants must feel distinct, strange and internally consistent. Do not define all its mysteries prematurely.

### Cross-realm rules
- Each realm has a distinct visual identity while sharing the overall Gothic Dark Fantasy Pixel Art language.
- Kael can communicate with inhabitants across all realms; language is not a routine barrier.
- Realm transitions should be near-instant with a short visual cue where possible.
- Traversal can be unstable: gates and crossing points may appear, shift or lead to unknown places.
- Cross-realm events and anomalies can affect more than one realm.
- Each realm has its own civilizations and communities.
- Realm travel can carry risk or cost.

## 6. Peoples, factions and eras — scope only

The world scope includes:
- Eight peoples/races.
- Six major factions.
- Seven historical eras.
- Ten main campaign chapters.

The following names are retained as **LEGACY DRAFT**, not locked final canon.

### Legacy draft: peoples
Human, Sylvari, Korvan, Thalassi, Varyn, Eidolon, Drakari, Nullborn.

### Legacy draft: factions
Iron Throne, Verdant Covenant, Free Seas, Veilkeepers, Archive of Ash, Eclipse Cult.

### Legacy draft: eras
The Silence, First Dawn, Age of Wonders, War of First Names, Great Fracture, Ashen Age, The Last Eclipse.

Each entry needs a dedicated profile covering origin, culture, geography, leadership, internal divisions, relationships, visual language and current status before being treated as final canon.

## 7. Firstborn

Confirmed names:
- Aurion
- Vareth
- Nymera

Their biographies, motivations, relationships, powers, historical actions and present status are unresolved. Do not assign definitive roles or moral alignments without approval.

## 8. History and chronology

The world has seven intended historical eras and a long history of civilizations, conflicts, lost knowledge and erased events.

The narrative should use:
- Primary sources.
- Conflicting historical records.
- Religious interpretations.
- Oral traditions.
- Ruins and inscriptions.
- Memory echoes.
- Institutional censorship.
- Deliberate misinformation.

Not every source is reliable. The player should be able to compare accounts and discover why they differ.

**Important:** The exact chronology, dates, causes and sequence of major events remain to be authored and approved.

## 9. Civilizations and social structures

The world is intended to contain:
- Cities and settlements with residents, work, governance and social groups.
- Guilds, academies and professional institutions.
- Religions, churches, sects and competing belief systems.
- Secret societies and hidden orders.
- Intelligence networks, informants and counterintelligence.
- Factions with political, military and economic interests.
- Merchants, trade routes, black markets and cross-realm trade.
- Scholars, archives, libraries and research communities.

Institutions must have independent interests and internal disagreement. Avoid treating any faction or religion as a single-minded block.

## 10. Living world and simulation rules

The world may simulate creatures, NPC routines, faction relations, economy, environmental change, calendar events and crises while the game is running.

### Freeze World rule
When the game is closed, world simulation freezes. No offline wars, NPC schedules, economic ticks or random world events occur while the application is not running.

### Simulation LOD
- **Active:** detailed simulation near the player.
- **Regional:** throttled updates for nearby regions.
- **Abstract:** compact state updates for distant regions.

Simulation must be deterministic enough to save and restore coherently. Do not run expensive full-world AI every frame.

## 11. Time and astronomy

The world calendar is intended to include day/night, weeks, months, seasons, festivals and astronomical phenomena such as eclipses and unusual celestial cycles.

Astronomical conditions may affect:
- Ritual availability.
- Ancient sites.
- Creature behavior.
- Realm crossings.
- Rare events.
- Historical and religious interpretations.

Do not invent exact orbital mechanics, calendar names or eclipse schedules until the world chronology is designed.

## 12. Economy and material culture

### Currency
A single shared currency inherited from an ancient empire is intended. Its exact name, symbols and origin story remain undecided.

Physical denominations include gold, silver and copper coins.

No banking accounts, digital balances or money transfers. Kael carries physical currency; physical vaults and chests may store wealth.

### Economy
Regional prices can vary through supply and demand. Trade includes merchants, caravans, supply contracts, black markets and cross-realm commerce.

### Property
Kael may own homes, shops, workshops and land, and may delegate management to NPCs. These systems must not force Kael into a ruler or army commander role.

## 13. Knowledge, rituals and supernatural practices

The world includes:
- A living ritual ecosystem.
- Research across history, creatures, alchemy, ancient technology, Resonance and the realms.
- Personal, public, restricted and lost archives.
- Simple translation as the default language accessibility rule.
- Forbidden knowledge with meaningful costs.
- Transmutation mastery in alchemy.
- Evolving artifacts and pacts.
- Ancient ruins with active systems, mechanisms and residual intelligence.

Research should be based on discoveries, records, experiments and contextual clues. Avoid turning every ancient text into a mandatory puzzle.

## 14. Religion and hidden organizations

Religions evolve, split, reform, compete and decline. Some myths may be distorted accounts of actual ancient beings or events.

Secret societies may span eras and realms. They can have:
- Internal ranks and factions.
- Long-term agendas.
- Intelligence networks.
- Political and economic influence.
- Conflicting interpretations of the same history.

Their influence must be shown through evidence and consequences, not only exposition.

## 15. Warfare and diplomacy

The world supports local conflict, regional warfare and large-scale wars involving logistics, intelligence, economics, diplomacy and territory.

Kael remains an independent combatant. He can intervene, support a side, undertake special operations or alter a conflict through personal actions without being required to command armies.

Diplomacy includes negotiation, mediation, alliances, treaties and political influence. Kael can act as an independent intermediary.

## 16. Visual and audio identity

### Visual
- 2D side-scrolling pixel art.
- Gothic Dark Fantasy.
- Victorian Gothic identity for Kael.
- Distinct realm palettes, architecture, materials and creatures.
- Cinematic camera effects without changing gameplay to 3D.
- Readable combat silhouettes and effects.

### Audio
- Area-specific music.
- Multi-phase boss music.
- Leitmotifs for Kael, Firstborn and factions.
- Environmental ambience.
- Combat, weapon, Resonance and summon sound effects.
- Adaptive music.
- Dialogue is text-only; non-verbal character sounds are allowed.

## 17. Inspirations and originality

Requested reference works:
- Lord of the Mysteries.
- Naruto.
- One Piece.
- Bleach.

Study structural lessons such as layered mysteries, internally consistent power systems, faction histories, distinct realms, generational conflicts and long-range narrative payoffs.

Do not copy protected characters, names, signature designs, unique abilities, scenes or plotlines. ELYNDRA must retain original cosmology, terminology, characters and story.

## 18. Canon safety rules

- Never mix ELYNDRA with ECLIPSE: THE LAST DOOR.
- Do not change Kael Varyn's name.
- Do not overwrite approved visual identity without review.
- Do not turn Resonance into limitless power.
- Do not introduce multiplayer or server requirements.
- Do not simulate the world while the game is closed.
- Do not promote legacy drafts to final canon without approval.
- Mark new ideas as proposals until accepted.
