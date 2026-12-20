# ELYNDRA — THE LAST ECLIPSE
# WEAPON PROFICIENCY & COMBAT ANIMATION SYSTEM SPECIFICATION

- **Document status:** PROPOSED — awaiting Game Director approval
- **Project:** ELYNDRA — THE LAST ECLIPSE
- **Engine target:** Godot 4.8, GDScript
- **Art target:** 2D side-scrolling pixel art
- **Character reference:** `docs/production/KAEL_VARYN_MODEL_SHEET_SPEC.md`
- **Scope:** Weapon families, proficiency presentation, combat animation, animation/gameplay synchronization, and production/QA requirements.
- **Important:** This document is a design and production specification only. It does not approve final combat balance, create production sprites, change story canon, or authorize implementation.

> **Approval rule:** All recommendations in this document remain PROPOSED until explicitly approved. Existing confirmed project facts and the approved Kael visual identity must be preserved.

---

## 1. Design principle — Form Follows Mastery

Kael Varyn is not permanently bound to one weapon or fighting school. He can learn to use different weapon families. His visible combat language should evolve with practice.

Proficiency should be communicated through more than attack speed or damage:
- **Stance and balance:** foot placement, center of mass, shoulder tension, and readiness.
- **Economy of motion:** unnecessary movement gradually disappears; grip and transitions become more deliberate.
- **Weapon control:** attack paths, point/edge alignment, recovery, and control of momentum.
- **Combat flow:** transitions between attacks, defense, movement, and recovery become more assured.
- **Defensive skill:** guard, deflection, parry, and counter behavior where the weapon supports them.

The visual progression must remain readable at the game's actual pixel scale. Beginner Kael should look inexperienced, not incompetent or comical. Advanced Kael should look practiced, not superhuman.

## 2. Weapon and equipment taxonomy

The initial proposal contains these weapon families:

1. **One-handed swords:** balanced reach, attack, and defense.
2. **Greatswords / two-handed swords:** broad reach and high commitment; movement uses the whole body and momentum.
3. **Daggers / dual blades:** short reach, close engagement, quick changes of direction.
4. **Axes:** committed cutting arcs and strong impact.
5. **Maces / warhammers:** blunt impact, stagger-oriented combat, grounded recovery.
6. **Spears / polearms:** long melee reach, thrusts, sweeps, and distance control.
7. **Bows / ranged weapons:** draw, aim, release, and recovery; ranged behavior must be designed separately from melee combos.
8. **Shields:** an off-hand equipment family / combat modifier, not necessarily a standalone primary weapon category.

### 2.1 Important taxonomy correction

A shield should not be treated as a mutually exclusive weapon family equivalent to a greatsword. It is generally an off-hand item that modifies the supported main-hand loadout and animation set.

Proposed combinations include:
- One-handed sword + shield.
- One-handed axe or mace + shield, if the final equipment rules allow it.
- Dual daggers / dual short blades.
- Two-handed weapon occupying both hands.
- Bow as a two-hand ranged loadout, with a defined transition to a permitted melee fallback if the game supports one.

The final playable list, equipment restrictions, and item combinations remain OPEN. Do not assume every possible combination is available.

## 3. Comparative animation identity

| Family | Tempo / reach | Body mechanics | Signature animation language |
|---|---|---|---|
| One-handed sword | Medium tempo / medium reach | Balanced stance; one-hand control | Compact horizontal and vertical cuts, thrusts, recoverable guard |
| Greatsword | Slow committed tempo / long melee reach | Lower center of mass; torso and hips drive the weapon | Large but controlled arcs, visible anticipation, momentum and follow-through |
| Daggers / dual blades | Fast tempo / short reach | Close stance; quick weight transfers | Short cuts, alternating hands, quick entries and exits; avoid gratuitous acrobatics |
| Axe | Medium or slow / medium reach | Shoulder, torso, and hip rotation | Committed diagonal or overhead arcs; weighty recovery |
| Mace / warhammer | Slow / medium reach | Stable footing and grounded impact | Direct impact, clear anticipation, strong hit reaction; no exaggerated shockwave unless gameplay supports it |
| Spear / polearm | Medium tempo / long melee reach | Extended reach, controlled hand spacing | Thrusts, recoveries, sweeps, and distance management |
| Bow / ranged | Draw-and-release cycle / long ranged reach | Stable feet, shoulder alignment, controlled draw | Nock, draw, aim, release, recovery; aim pose must read clearly |
| Shield + compatible main hand | Depends on main-hand weapon | Guarded profile; shield protects a defined angle | Guard, shield deflect, bash if approved, and main-hand counter |

These descriptions establish animation identity, not final frame counts, damage values, attack speed, or exact hitbox sizes.

## 4. Weapon proficiency progression

Each supported weapon family has its own proficiency track. The initial proposal uses three readable presentation bands. Exact XP thresholds, levels, and unlock conditions are OPEN.

### 4.1 Beginner

- **Stance:** slightly tense shoulders; grip and spacing are functional but not fully natural.
- **Movement:** more visible adjustment steps and less efficient transitions.
- **Attacks:** simpler combinations; longer recovery and more committed transitions.
- **Defense:** basic guard only where appropriate; deflections are unreliable or unavailable according to the eventual combat rules.
- **Art direction:** show uncertainty through timing and weight transfer, not through distorted anatomy or intentionally poor-quality drawing.

### 4.2 Intermediate

- **Stance:** more stable base; relaxed shoulders; grip and hand spacing become consistent.
- **Movement:** cleaner transitions between movement and attacks.
- **Attacks:** additional combo links may become available; recovery becomes more controlled.
- **Defense:** more reliable deflection / parry behavior for weapon families that support it.
- **Art direction:** improve anticipation, alignment, and follow-through while preserving the weapon's distinct identity.

### 4.3 Advanced

- **Stance:** efficient, adaptable balance; minimal unnecessary movement.
- **Movement:** confident transitions and deliberate repositioning.
- **Attacks:** broader combo vocabulary and cleaner transitions; optional cancel windows only at deliberately authored points.
- **Defense:** skilled parry and counter opportunities where supported by weapon design.
- **Art direction:** precision and control, not constant high-speed motion or weightless movement.

### 4.4 Balance and fairness constraints

- Proficiency must not make Kael invulnerable.
- Do not remove all recovery, stagger, or commitment from Advanced attacks.
- Do not grant universal parry to weapons that cannot plausibly perform it.
- Animation improvements and numerical combat bonuses must be separately tunable.
- Avoid making a high-proficiency weapon strictly superior in every situation; weapon identity and trade-offs must remain meaningful.
- Do not implement numerical XP, damage, speed, stagger resistance, or frame-window values from this document alone.

## 5. Animation coverage matrix

The matrix below is a planning baseline, not a requirement that all families share identical clips.

| Animation group | Sword 1H | Greatsword | Daggers | Axe / Hammer | Spear / Polearm | Bow | Shield loadout |
|---|---|---|---|---|---|---|---|
| Idle / ready | Required | Required | Required | Required | Required | Required | Guarded variant |
| Walk / run | Required | Required | Required | Required | Required | Required | Loadout variant |
| Attack anticipation | Required | Required | Required | Required | Required | Draw / aim prep | Main-hand specific |
| Light attack chain | Required | Required | Required | Required | Required | N/A; ranged cycle | Main-hand specific |
| Heavy attack | Proposed | Required | Proposed | Required | Proposed | Charged shot only if designed | Main-hand specific |
| Guard | Weapon-specific | Weapon-specific | Optional / evade focus | Weapon-specific | Weapon-specific | Not a melee guard | Required |
| Deflect / parry | Proposed | Proposed | Weapon-specific | Weapon-specific | Proposed | N/A unless a special design is approved | Shield deflect |
| Dodge / evade | Required | Required | Required | Required | Required | Required | Loadout-aware |
| Hurt / stagger | Shared base with loadout-aware pose variants | Same | Same | Same | Same | Same | Shield reaction variant |
| Death | Shared base; weapon-aware fall / release where needed | Same | Same | Same | Same | Same | Same |

**Important:** “Required” means the gameplay state needs a readable presentation. It does not mean a unique full sprite sheet must be authored for every weapon and proficiency tier. Reuse shared body motion where it remains physically credible; author unique weapon, hand, torso, and cloak motion where the silhouette or mechanics demand it.

### 5.1 Core animation states

Plan for the following state groups:
- Idle / ready.
- Walk / run.
- Attack anticipation.
- Light attack sequence.
- Heavy attack / charged attack where supported.
- Guard / block.
- Deflect / parry / counter where supported.
- Dodge / evade.
- Hurt / stagger / recovery.
- Death.
- Equip / unequip / weapon transition if combat swapping is approved.
- Ranged draw / aim / release / reload or recovery for bow-like weapons.

Exact frame counts must be established by a style test and in-engine review. Do not lock every animation to the same number of frames.

## 6. Proficiency-driven animation selection

The animation system should select an appropriate motion based on at least:
- Equipped main-hand weapon definition.
- Equipped off-hand item, if any.
- Weapon family / combination.
- Proficiency band for the relevant family.
- Current combat state and movement state.
- Facing direction and current action constraints.

Recommended naming convention (PROPOSED):
`kael_{family}_{proficiency}_{state}_{variant}`

Examples:
- `kael_sword1h_beginner_idle`
- `kael_sword1h_advanced_attack_light_01`
- `kael_greatsword_intermediate_attack_heavy`
- `kael_bow_beginner_aim`
- `kael_sword_shield_advanced_guard`

The implementation may use a different internal naming scheme if it is more maintainable. The key requirement is deterministic selection and a clear fallback when a specific clip is missing.

### 6.1 Do not multiply every asset unnecessarily

A naive design could require a complete duplicate animation set for every weapon × proficiency × equipment combination. This would create excessive production cost.

Prefer a layered or modular approach where technically viable:
- Shared body base for compatible movement states.
- Weapon-hand / weapon layer for grip and weapon silhouette.
- Off-hand / shield layer where relevant.
- Cloak layer with controlled follow-through.
- Dedicated full-body clips for actions whose mechanics demand unique body motion.

Layering must not create visible joint gaps, incorrect hand placement, weapon clipping, or inconsistent pixel scale. If a composite pose cannot meet quality standards, use a dedicated full-body animation instead.

## 7. Weapon layers, canvas, pivot, and cloak

### 7.1 Character canvas and anchor

Preserve the Kael Model Sheet conventions:
- Character frame canvas: 64×64 px.
- Approximate visible character height: 50 px.
- Foot baseline: Y = 60.
- Use the bottom-center foot anchor as the shared character reference.

The 64×64 body canvas is not a hard clipping boundary for long weapons. Greatswords, spears, bows, and attack arcs may extend beyond the body canvas.

### 7.2 Proposed node / layer concept

A possible Godot scene composition is:

```text
Kael (CharacterBody2D)
├── BodyVisual (Node2D)
│   ├── BodySprite
│   ├── HeadOrHairLayer
│   ├── CloakLayer
│   └── EquipmentOverlay (optional)
├── WeaponPivot (Node2D)
│   └── WeaponVisual (Sprite2D / AnimatedSprite2D)
├── OffhandPivot (Node2D)
│   └── OffhandVisual (Sprite2D / AnimatedSprite2D)
├── AnimationPlayer
├── AnimationTree (only if justified by the final state design)
└── HitboxRoot
```

This is a proposed structure, not a mandate to refactor the current project scene. The implementation team must inspect the existing project before changing its node hierarchy.

### 7.3 Weapon pivot requirements

- Weapon pivot attaches to a stable hand anchor.
- Weapon-specific grip offsets are data-driven.
- Long weapon artwork may occupy a larger transparent canvas or a separate sprite resource.
- Keep the character's foot anchor and world position stable when swapping weapon visuals.
- Validate draw order in front of / behind the body for every facing direction.
- Prevent the weapon from being clipped by the body sprite's 64×64 canvas.
- Avoid changing collision geometry merely to accommodate visual weapon length.

### 7.4 Cloak behavior

The cloak should reinforce weight and movement:
- Idle: subtle, restrained movement only if the scene supports it.
- Walk / run: delayed follow-through behind the body.
- Heavy attack: follows the torso's rotation and momentum.
- Hurt / death: reacts to the body motion without obscuring the silhouette.

Do not rely on expensive or unpredictable real-time cloth simulation for a pixel-art character. Prefer authored frames or controlled animation offsets. Keep the cloak readable and avoid excessive pixel jitter.

## 8. Gameplay and animation synchronization

### 8.1 Hitbox / hurtbox timing

- Attack hitboxes must activate only during authored active frames.
- Use AnimationPlayer method tracks, animation call methods, or another deterministic Godot 4.8 mechanism to signal hitbox activation and deactivation.
- Separate anticipation, active, and recovery phases.
- Avoid applying damage on every frame while an overlap persists; define per-swing hit registration rules.
- Keep collision geometry independent from decorative weapon pixels, then tune it against the actual attack motion.

### 8.2 Cancel windows

Cancel windows are PROPOSED and should be introduced conservatively:
- Only explicitly authored attack states may be cancelled.
- Beginner may have fewer or no cancel opportunities.
- Intermediate may gain limited transitions if balance requires them.
- Advanced may gain selected dodge / parry cancels, not universal cancellation at every recovery frame.
- A cancel must not duplicate damage, bypass cooldowns, or allow unintended infinite loops.

### 8.3 Impact feedback

- Hit-stop and camera shake may be used for selected heavy impacts.
- Keep the duration and intensity tunable by weapon family and attack.
- Do not apply large shake to every hit; preserve readability and accessibility.
- VFX must not obscure Kael, enemy silhouettes, or hit timing.
- Avoid implying elemental or supernatural effects unless separately approved by the art / lore direction.

## 9. Godot 4.8 data-driven implementation proposal

This section is an interface proposal for the implementation team, not production-ready code. The snippets below demonstrate Godot 4 syntax; they intentionally omit gameplay balance and progression formulas.

### 9.1 WeaponDefinition Resource

```gdscript
class_name WeaponDefinition
extends Resource

enum WeaponCategory {
    ONE_HANDED_SWORD,
    GREATSWORD,
    DUAL_BLADES,
    AXE,
    HAMMER,
    SPEAR,
    BOW
}

@export var weapon_id: StringName
@export var category: WeaponCategory = WeaponCategory.ONE_HANDED_SWORD
@export var base_damage: float = 1.0
@export var attack_range: float = 1.0
@export var attack_speed_multiplier: float = 1.0
@export var animation_prefix: StringName
@export var uses_offhand: bool = false
```

A shield should be represented as an off-hand equipment definition or compatible equipment property, rather than forcing every shield combination into a separate primary weapon category.

### 9.2 WeaponProficiency tracker

```gdscript
class_name WeaponProficiency
extends RefCounted

signal proficiency_leveled_up(category: int, new_level: int)

enum ProficiencyLevel {
    BEGINNER,
    INTERMEDIATE,
    ADVANCED
}

# Key: WeaponDefinition.WeaponCategory
# Value: project-defined progression data for that category.
var weapon_categories: Dictionary = {}

func add_experience(category: int, amount: float) -> void:
    # TODO: implement only after XP thresholds and progression rules
    # have been approved in the combat design.
    pass
```

Implementation notes:
- Store progression separately for each supported weapon category.
- Define save/load serialization explicitly.
- Validate category keys and reject negative or invalid XP.
- Emit the level-up signal only when a real threshold is crossed.
- Keep thresholds and numerical bonuses in data/resources rather than hardcoding them in animation code.

### 9.3 Animation selection responsibilities

Suggested responsibilities:
- **WeaponDefinition:** identifies weapon family, hand usage, and animation metadata.
- **WeaponProficiency:** stores the character's proficiency for each family.
- **CombatStateController:** owns combat-state transitions and action permissions.
- **Animation resolver:** chooses the best available clip for weapon + proficiency + state, then falls back predictably.
- **Hitbox controller:** enables and disables attack collision during the authored active window.

Do not put all combat rules inside an AnimationPlayer script. Animation should present the action; combat state and hit registration should remain deterministic and testable.

### 9.4 Godot architecture caution

The existing project must be inspected before adding or replacing nodes, autoloads, scripts, or resources. This document does not authorize broad refactoring. Prefer small, testable changes and preserve the current project structure unless a specific implementation need is demonstrated.

## 10. Production pipeline and QA gates

1. **Review this specification.** Resolve taxonomy, swapping, proficiency rewards, and animation scope.
2. **Create an animation storyboard.** Define poses and action phases for each family before mass generation.
3. **Produce one representative test set.** Start with one-handed sword at Beginner and one comparison set at Advanced. The sword is a pipeline test, not a permanent weapon restriction.
4. **Import into Godot 4.8.** Verify pixel filtering, frame alignment, foot anchor, weapon pivot, draw order, and animation playback.
5. **Test gameplay synchronization.** Check hitbox timing, damage registration, cancel windows, and recovery.
6. **Review readability.** Inspect at native gameplay scale, not only zoomed in.
7. **Approve the pilot.** Only after the representative set passes should the team expand to the next weapon family.
8. **Expand proficiency variants.** Reuse compatible components; create unique full-body animations where required.
9. **Regression test.** Recheck all existing movement, combat, save/load, and equipment behavior after integration.

### 10.1 Minimum QA checklist

- [ ] Kael's face, hair, cloak, clothing, and proportions remain consistent.
- [ ] Foot baseline and pivot remain stable across frames.
- [ ] No weapon is clipped by a 64×64 body canvas.
- [ ] Grip and hand placement match the weapon.
- [ ] Weapon does not pass through Kael's body in an unintended way.
- [ ] No visible one-pixel jitter caused by inconsistent frame alignment.
- [ ] Attack active frames match hitbox activation.
- [ ] One attack does not register repeated unintended hits.
- [ ] Recovery and cancel windows behave as designed.
- [ ] Missing animation clips use a safe fallback.
- [ ] All assets retain correct transparency and nearest-neighbor pixel presentation.
- [ ] Animations remain readable at native game scale.

## 11. Open questions and Game Director recommendations

### Q1. Can Kael swap weapons during combat?

**Decision: APPROVED by the Game Director on 2026-12-21.**

Suggested rule:
- Weapon swapping can be assigned to a hotkey or command.
- Swapping is allowed only when Kael is not in a locked action state, such as the active portion of an attack, hit-stun, death, or another explicitly restricted state.
- A short equip / transition animation communicates the change.
- Two-handed weapons and shield combinations must respect hand-occupancy rules.
- The player may still use the equipment menu outside combat.

This provides tactical flexibility without allowing instantaneous, animation-breaking loadout changes. Detailed input mapping and the exact list of locked states remain implementation details to be specified during the combat-state design.

### Q2. Does proficiency unlock active skills, or only passive bonuses and animation improvements?

**Decision: APPROVED by the Game Director on 2026-12-21.**

- **All proficiency bands:** visibly improve stance, grip, transitions, and weapon handling.
- **Passive development:** modest, weapon-specific improvements may be considered, but should not erase weapon weaknesses.
- **Active techniques:** selected weapon-specific techniques may unlock at meaningful milestones.
- **Advanced techniques:** should reward commitment and mastery, not simply add more attacks to every combo.
- **No universal skill unlock:** a technique must make sense for the weapon family and remain distinct from other families.

Skill names, damage values, cooldowns, XP thresholds, and unlock levels remain OPEN and must be balanced in a later combat-progression design.

### Additional questions

- Which weapon families are available in the opening portion of the game?
- Can Kael equip a shield with every one-handed weapon, or only selected combinations?
- Are dual blades treated as one weapon loadout or two separately equipped items?
- Which weapon families support parry, deflect, block, or evade as their primary defense?
- Is proficiency gained through use only, training, quests, or a combination?
- How should offline progression interact with weapon proficiency, if at all?

## 12. Decision status

| Topic | Current status |
|---|---|
| Kael can use multiple weapon families | CONFIRMED by the project owner's direction |
| Weapon handling changes with proficiency | CONFIRMED by the project owner's direction |
| 64×64 character canvas and Y=60 foot baseline | Existing Kael Model Sheet convention |
| Eight initial weapon / equipment families | PROPOSED |
| Three proficiency bands | PROPOSED |
| Shield as off-hand equipment modifier | PROPOSED correction |
| Modular weapon and off-hand layers | PROPOSED technical direction |
| Limited combat weapon swapping with transition animation and state restrictions | APPROVED |
| Hybrid proficiency rewards: visual mastery + modest passive growth + selected weapon-specific active techniques | APPROVED |
| XP thresholds, stats, exact frame counts, hitbox dimensions | OPEN |
| Final animation asset list and production schedule | OPEN |

---

## 13. Game Director approval record

**Approved on:** 2026-12-21

The Game Director has explicitly approved both recommendations below:

1. **Combat weapon swapping:** Kael may change weapons during combat, but the swap must use a transition animation and be blocked during defined locked action states. Exact state rules and input mapping remain to be designed.
2. **Hybrid proficiency progression:** proficiency affects visual handling and animation, may grant modest weapon-specific passive improvements, and may unlock selected active techniques appropriate to the weapon family. Numerical balance and unlock details remain OPEN.

This approval resolves Q1 and Q2 only. It does not approve every proposed weapon category, exact proficiency thresholds, animation frame counts, combat values, or the complete production asset list.

**Updated production gate:** The two progression-policy decisions are approved. Before mass animation generation, the Game Director must still approve the initial playable weapon roster, the pilot storyboard / frame plan, and the technical art test in Godot.
