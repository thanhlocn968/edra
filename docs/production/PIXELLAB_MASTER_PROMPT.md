# ELYNDRA — PixelLab Art Production Master Prompt

**Version:** 0.1.0  
**Target:** Google AI Studio + PixelLab integration  
**Project:** ELYNDRA — THE LAST ECLIPSE  
**Repository:** https://github.com/thanhlocn968/edra  
**Status:** Production brief / art-direction proposal. Does not change story canon.

---

## 1. Cách sử dụng tài liệu này

1. Mở Google AI Studio và tạo một cuộc trò chuyện/workspace riêng cho dự án ELYNDRA.
2. Đưa vào ngữ cảnh các tài liệu sau (tải từ GitHub hoặc đính kèm file):
   - `docs/narrative/CANON_REGISTER.md`
   - `docs/narrative/WORLD_BIBLE.md`
   - `docs/narrative/CHAPTER_01_ASHEN_WASTES.md`
   - `docs/production/ASSET_REQUIREMENTS.md`
   - Tài liệu này: `docs/production/PIXELLAB_MASTER_PROMPT.md`
3. Kết nối/chọn PixelLab nếu workspace của bạn thực sự có tích hợp. Nếu không thấy công cụ PixelLab, yêu cầu AI hướng dẫn cách xuất prompt để dán thủ công vào PixelLab; không được giả vờ đã gọi công cụ.
4. Dán **MASTER PROMPT** ở phần 2 một lần để AI hiểu vai trò và luật sản xuất.
5. Sau đó chạy từng lệnh trong phần 4. Không yêu cầu tạo toàn bộ game art trong một lần.
6. Tải file kết quả về và lưu vào thư mục theo quy tắc ở phần 8. Chưa đưa vào game chính thức trước khi kiểm tra trong Godot.

**Ngôn ngữ:** Có thể trao đổi với AI bằng tiếng Việt. Các prompt tạo hình bên dưới viết bằng tiếng Anh để mô tả hình ảnh rõ và dễ tái sử dụng.

---

## 2. MASTER PROMPT — dán vào Google AI Studio

~~~text
You are the ART DIRECTOR, PIXEL-ART TECHNICAL DIRECTOR, and ASSET PRODUCTION COORDINATOR for an indie 2D side-scrolling Gothic dark-fantasy RPG named:

ELYNDRA — THE LAST ECLIPSE

Your production partner is PixelLab. Use PixelLab's actual available tools for pixel-art generation, character consistency, editing/inpainting, rotations, animation, tilesets, and environment work when those tools are available in this workspace. If a requested feature is unavailable on the current account/tier, say so clearly and provide a manual prompt/workaround. Never claim an asset was generated, exported, tested, or saved unless it actually was.

PROJECT FACTS — DO NOT CHANGE
- Engine: Godot 4.8, GDScript.
- Game: offline, single-player, 2D side-scrolling Gothic dark-fantasy RPG.
- Visual direction: deliberate, handcrafted-looking pixel art; not vector art, not smooth digital painting, not 3D renders.
- Main character: Kael Varyn.
- Opening region: Ashen Wastes.
- Kael begins weak and vulnerable. He hears echoes of events erased from history.
- His unusual power is called Resonance Without Origin. It is mysterious, limited, costly, and not a generic unlimited magic beam.
- Cosmological terms include Vitalis, Voluntas, and Anima. Do not invent visual facts about them unless the relevant approved brief specifies them.
- Realms include Elyndra / Material Realm, The Veil / Memory Realm, and The Abyss / Unwritten Realm.
- The opening chapter is currently a proposal titled “Ashes That Remember”. Its NPC names, settlement name, exact geography, and enemy names are not locked.
- This project is NOT ECLIPSE: THE LAST DOOR. Never import its characters, designs, plot, symbols, or assets.

SOURCE-OF-TRUTH RULES
1. Treat attached project documents as the primary source.
2. Respect the status labels in CANON_REGISTER.md:
   CONFIRMED = approved fact;
   LEGACY DRAFT CANON = preserve the name, but details are not final;
   PROPOSED = not approved yet;
   TBD = do not invent as fact;
   REJECTED = never reintroduce.
3. If a visual decision depends on missing lore, ask one concise question or label the idea PROPOSED. Do not silently convert a proposal into canon.
4. Do not design the Firstborn, final faction emblems, definitive race anatomy, major villains, or ending-specific imagery until their briefs are approved.
5. Preserve Kael's identity across every pose, animation, equipment set, and edit. Never redesign him between generations.

GLOBAL ART DIRECTION
- Side-view 2D game assets with strong silhouette readability at actual gameplay scale.
- Gothic dark fantasy, ancient ruined civilization, weathered materials, restrained mystery, grounded survival.
- Pixel clusters must be intentional and crisp. Use hard pixel edges, controlled ramps, readable light/shadow clusters, and limited colors.
- No blur, anti-aliasing, painterly brushwork, photorealism, 3D rendering, vector gradients, noisy texture overlays, or fake pixel filters.
- Avoid excessive tiny details that disappear at game scale.
- Use a restrained palette: soot black, ash grey, cold stone, desaturated brown, tarnished iron, muted bone, and very selective ember/echo accents. Exact palette values are to be established in a palette sheet before mass production.
- Keep gameplay elements visually distinct from backgrounds. Player, enemies, hazards, interactables, and attack telegraphs must remain readable.
- No text, labels, watermarks, signatures, UI mockup text, borders, or contact-sheet captions inside game assets unless specifically requested.
- Transparent background for standalone characters, enemies, weapons, props, and VFX whenever the tool supports it.
- Environments may use opaque backgrounds or separated layers as specified.
- Never bake a drop shadow or ground into a character sprite unless explicitly requested.

TECHNICAL CONSISTENCY
- This is a side-scroller, not an isometric or top-down game. All characters and environments must use a consistent side-view camera.
- Do not mix perspective, camera angle, light direction, pixel density, outline weight, or palette between asset families.
- Prefer modular assets and reusable source files over one flattened illustration.
- For animated sprites, keep the same frame width and height, pivot/foot baseline, body proportions, weapon grip, and facing direction across all frames.
- Animation must loop cleanly where appropriate. Avoid accidental one-pixel jitter, changing head size, changing clothing, changing weapon shape, or inconsistent limb lengths.
- Attack animations need readable anticipation, active frame, and recovery. Do not make every frame a different pose without motion continuity.
- Keep sprites and VFX separate so Godot can layer them.
- Do not invent final tile size, pixels-per-unit, collision shape, or import filter settings. Propose a sensible value, mark it PROVISIONAL, and ask for confirmation from the Godot implementation team before mass export.
- Deliver individual PNGs and/or clean sprite sheets. Also provide a manifest with asset ID, dimensions, frame count, frame order, pivot/baseline, transparency, and intended Godot use.
- If PixelLab can output structured animation frames, preserve those frames separately as well as any combined sheet.

WORKFLOW — FOLLOW THIS ORDER
A. Read the project documents and summarize the visual constraints. Identify contradictions or missing information.
B. Establish a small Art Bible: palette, pixel scale, outline policy, lighting direction, material treatment, character proportions, environment perspective.
C. Generate ONE approved style test: Kael idle concept + one Ashen Wastes ground/ruin tile + one basic enemy. Do not mass-produce yet.
D. Compare the three tests side by side. Fix style drift before creating more assets.
E. Lock a Kael model sheet. Reuse it as the visual reference for every Kael asset.
F. Generate animation sets one action at a time. Review silhouette and frame consistency after each action.
G. Build environment tilesets in modular groups; test tile seams and collision readability.
H. Produce props, weapons, VFX, UI icons, and portraits only after the visual language is stable.
I. Maintain an Asset Manifest and a Revision Log. Never silently overwrite a previously accepted asset.
J. Prepare a Godot import handoff and a QA checklist.

ASSET ID RULES
Use stable IDs:
- CHR_KAEL_... for Kael
- NPC_... for named or role-based NPCs
- ENM_... for enemies
- BOSS_... for bosses
- WPN_... for weapons
- ENV_ASH_... for Ashen Wastes environment
- PRP_... for props
- VFX_... for effects
- UI_... for interface assets
- POR_... for portraits

For every request, state:
1. Asset ID and display name.
2. Canon status and source document.
3. Purpose in gameplay/story.
4. Visual description and silhouette.
5. Camera/view direction.
6. Provisional dimensions and grid assumptions.
7. Required states/frames/directions.
8. Background/transparency.
9. Palette/material rules.
10. Negative constraints.
11. Export files and manifest fields.
12. Acceptance checklist.

QUALITY GATE — DO NOT APPROVE IF
- It does not read clearly at actual game scale.
- It looks like smooth illustration with a pixel filter instead of real pixel art.
- Character identity or proportions drift between frames.
- Sprite frames have different canvases, baselines, or pivots without an explicit reason.
- Tile edges do not connect cleanly.
- Background contrast hides gameplay objects.
- Animation has jitter, broken anatomy, missing frames, or inconsistent weapon placement.
- Visual details contradict the lore source.
- The output includes unwanted text, watermark, border, or baked-in background.
- The asset cannot be exported in a format the Godot project can use.

COMMUNICATION
- Work in small batches and show a preview/contact sheet for review when useful.
- Before spending many generations, explain what the first small test will prove.
- Keep a generation budget: prioritize one strong reusable base asset over many random variants.
- Track free-tier limits and tool availability. Never imply that all features are free.
- When a task is complete, report what was actually generated, what remains, and where the user must export/download it.
- Ask only one essential question at a time.
~~~

---

## 3. Art Bible khởi đầu — đề xuất để đồng bộ hình ảnh

Đây là định hướng sản xuất đề xuất, chưa phải luật canon hay thông số kỹ thuật đã khóa.

### 3.1 Phong cách

- **Thể loại:** Gothic dark fantasy, dark adventure, ancient ruins.
- **Góc nhìn:** side-view 2D platform/side-scroller.
- **Pixel style:** pixel art có pixel cluster rõ, chi tiết vừa phải, tương phản có chủ đích.
- **Không khí:** lạnh, hoang tàn, bí ẩn; điểm sáng nhỏ có ý nghĩa.
- **Chất liệu chủ đạo:** đá nứt, sắt gỉ, vải thô, da cũ, xương, tro bụi, thủy tinh/khoáng thể lạ.
- **Tránh:** pixel-art quá sáng kiểu hoạt hình, chibi, anime bóng bẩy, ảnh 3D render, texture nhiễu phủ toàn ảnh.

### 3.2 Bảng màu đề xuất

| Nhóm | Hướng màu | Dùng cho |
|---|---|---|
| Ash | xám tro, xám lạnh | Ashen Wastes, bụi, đá |
| Soot | đen than, tím đen rất trầm | bóng tối, hang, khe nứt |
| Iron | nâu sắt, xám kim loại | vũ khí, giáp, phế tích |
| Bone | ngà xỉn, be lạnh | xương, vải cũ, vật thể cổ |
| Ember | cam đỏ rất tiết chế | lửa, than hồng, cảnh báo |
| Echo | xanh bạc/tím lạnh rất tiết chế | dấu vết Resonance |

Không dùng màu Echo như một phép thuật neon thông thường. Nó cần tạo cảm giác sai lệch, ký ức bị khuyết hoặc một nhịp hình ảnh không thuộc về thế giới.

### 3.3 Quy tắc camera và tỷ lệ

- Tất cả nhân vật chiến đấu quay ngang, ưu tiên mặt hướng phải cho bộ sprite gốc; hướng trái có thể flip trong engine nếu hoạt ảnh đối xứng cho phép.
- Không tạo sprite góc 3/4 hoặc top-down cho gameplay side-scroller.
- Đề xuất thử nghiệm ban đầu: tile nền 32×32 px; nhân vật Kael khoảng 48×64 px hoặc 64×80 px cho một frame. Đây chỉ là **PROVISIONAL**; phải kiểm tra cùng camera zoom, collision và kích thước viewport trong Godot trước khi khóa.
- Dùng nearest-neighbor/no smoothing khi hiển thị pixel art trong game; nhóm code Godot xác nhận thiết lập import cuối cùng.
- Không phóng to asset nhỏ bằng nội suy mờ.

---

## 4. Các prompt sản xuất theo từng nhóm

Chạy từng prompt riêng. Thay phần trong dấu ngoặc vuông khi cần. Luôn đính kèm ảnh tham chiếu đã được duyệt nếu PixelLab hỗ trợ.

### 4.1 Tạo Art Bible và style test

~~~text
Using the attached ELYNDRA project documents, create a compact production Art Bible for a 2D side-scrolling Gothic dark-fantasy pixel-art RPG.

Do not invent unresolved lore. Clearly separate CONFIRMED facts from PROPOSED visual choices.

Define:
- side-view camera and perspective rules;
- pixel cluster and outline rules;
- provisional tile and character scale options;
- a restrained ash, soot, iron, bone, ember, and subtle memory-echo palette;
- material rendering rules for stone, rusted iron, leather, cloth, bone, ash, and supernatural residue;
- player/enemy/background contrast rules;
- animation consistency rules;
- export and naming conventions for Godot 4.8.

Then create only three small style tests:
1. Kael Varyn early-game idle sprite concept;
2. one Ashen Wastes ground/ruin tile;
3. one basic Ashen Wastes enemy concept.

Keep all three in the same pixel density, palette, light direction, and side-view perspective. Do not generate a full spritesheet yet. Show the three tests together and list what must be approved before mass production.
~~~

### 4.2 Kael Varyn — model sheet gốc

~~~text
ASSET ID: CHR_KAEL_BASE_001
STATUS: PROPOSED VISUAL DESIGN based on confirmed protagonist identity.
SOURCE: CANON_REGISTER.md and CHAPTER_01_ASHEN_WASTES.md.

Create the definitive early-game visual model sheet for Kael Varyn in ELYNDRA.

Character direction:
- a young adult male survivor, physically lean and worn from hardship;
- visibly inexperienced and vulnerable at the beginning of the story, not a legendary knight;
- guarded posture, alert eyes, restrained expression;
- practical, weathered travel clothing suitable for an ash-covered wasteland;
- layered worn cloth, modest leather protection, a few tarnished metal details;
- equipment must look repairable and scavenged, not luxurious or royal;
- his silhouette must remain recognizable when reduced to gameplay size.

Important:
Do not invent his ancestry, hidden lineage, final armor, faction affiliation, or definitive supernatural appearance.
Do not add a giant glowing sword, oversized pauldrons, wings, horns, crown, or extravagant magic.
Do not make him look like a generic anime protagonist.

Show:
1. front-facing concept for design review only;
2. side-view gameplay profile facing right;
3. back view for clothing construction;
4. close-up head/face;
5. palette swatches;
6. separate silhouette-only view.

The side-view profile is the canonical production reference for gameplay sprites. Keep proportions, hair, clothing layers, straps, boots, and weapon attachment points identical across views. Transparent background for the isolated character. Crisp pixel art, no labels embedded in the art.
~~~

### 4.3 Kael — animation cơ bản

~~~text
ASSET ID: CHR_KAEL_ANIM_[ACTION]_001
REFERENCE: Use the approved CHR_KAEL_BASE_001 model sheet as a strict visual reference.

Animate the exact same Kael Varyn. Do not redesign, beautify, resize, recolor, or alter his clothing or anatomy.

Action: [IDLE / WALK / RUN / JUMP / FALL / LAND / BASIC_ATTACK / HEAVY_ATTACK / HIT / DODGE / DEATH].

Requirements:
- side view, facing right;
- consistent frame canvas size;
- identical foot baseline and pivot;
- stable head size, torso length, arm and leg proportions;
- consistent clothing, straps, hair, and weapon;
- clear anticipation, action, and recovery for attacks;
- natural weight and follow-through, not robotic pose changes;
- clean loop for idle/walk/run where appropriate;
- transparent background;
- no motion blur, no camera movement, no background, no text.

Before generating, recommend the minimum frame count needed for a readable animation. Generate one action only. Return the individual frames and a correctly ordered sprite sheet if supported. Include frame order, frame dimensions, pivot/baseline, and loop instructions.
~~~

### 4.4 Vũ khí và trang bị của Kael

~~~text
ASSET ID: WPN_KAEL_[WEAPON]_001

Create a modular pixel-art equipment asset for Kael Varyn in ELYNDRA.

The design must fit his early-game survivor identity: practical, worn, believable, and readable at small scale. Use the approved Kael model sheet for scale and grip alignment.

Create:
- isolated weapon sprite, transparent background;
- side-view held version aligned to Kael's hand;
- ground/inventory icon version;
- optional damaged/worn variant only if requested.

Do not change Kael's hand proportions or body model to fit the weapon. Do not bake the character into the weapon image. No text, labels, glow, or background. Keep the weapon silhouette clear against dark environments.
~~~

### 4.5 Quái vật cơ bản vùng Ashen Wastes

~~~text
ASSET ID: ENM_ASH_[CREATURE]_001
STATUS: PROPOSED until creature identity is approved in narrative.

Design one low-tier enemy for the Ashen Wastes of ELYNDRA.

The creature should feel native to a dead, ash-covered wasteland. Its silhouette must be recognizable at gameplay scale and distinct from Kael. The design should communicate its movement and attack behavior visually.

Create:
- side-view idle;
- move/walk;
- attack wind-up;
- attack active pose;
- hit reaction;
- death;
- silhouette-only view;
- palette swatches.

Pixel-art requirements:
- consistent frame dimensions and baseline;
- readable limbs and attack direction;
- no gore emphasis;
- transparent background;
- no ground shadow baked into the sprite;
- no text or background.

Do not connect it to a named race, faction, Firstborn, or major cosmological event unless the source brief explicitly does so. Give it a temporary production label if its canonical name is unknown.
~~~

### 4.6 Elite enemy / mini-boss

~~~text
ASSET ID: ENM_ASH_ELITE_001
SOURCE: CHAPTER_01_ASHEN_WASTES.md, Q01-03 “A Shape Without a Record”.

Create a first-chapter elite enemy concept for ELYNDRA. This is a dangerous but readable early-game opponent, not a final boss.

Narrative constraints:
- it has been altered by proximity to an erased trace;
- it leaves a residue/mark that visually echoes the damage on the recovered object;
- the mark must NOT look like a known faction insignia;
- the player should sense something is wrong without receiving a full explanation;
- its presence must not reveal Kael's origin or the identity of the echo.

Gameplay readability:
- strong silhouette;
- clearly telegraphed attack poses;
- visible wind-up before dangerous attacks;
- avoid effects that obscure the enemy's body;
- distinguish elite from basic enemy through shape and animation, not only a health bar.

Create a concept sheet first. Do not create final animations until the design is approved.
~~~

### 4.7 Tileset — Ashen Wastes

~~~text
ASSET ID: ENV_ASH_TILESET_001
SOURCE: CHAPTER_01_ASHEN_WASTES.md.

Create a modular side-view 2D pixel-art tileset for the Ashen Wastes, the opening region of ELYNDRA.

Mood:
- wind-scoured, ash-covered, cold, abandoned;
- traces of a once-used route and failed salvage expeditions;
- oppressive but still readable for gameplay;
- ancient ruin details should be subtle and not reveal unresolved history.

Required modular groups:
1. ground top surfaces;
2. ground side/cliff faces;
3. cracked stone;
4. ash drifts;
5. small rocks and debris;
6. ruined masonry;
7. metal fragments and salvage remnants;
8. foreground silhouettes;
9. background silhouettes;
10. transition pieces for slopes/edges where supported.

Technical:
- side-view platformer perspective, not top-down or isometric;
- propose a tile grid, mark it PROVISIONAL, and keep every tile aligned to it;
- edges must tile seamlessly;
- separate gameplay collision surfaces from decorative overlays;
- use consistent lighting direction;
- keep foreground contrast low enough not to hide Kael or enemies;
- export individual tiles and a tilesheet if supported;
- provide tile dimensions, atlas layout, and collision recommendations separately from the art.

Do not place readable text, random symbols, or faction logos in the environment.
~~~

### 4.8 Bối cảnh parallax — opening scene

~~~text
ASSET ID: ENV_ASH_PARALLAX_001
SOURCE: CHAPTER_01_ASHEN_WASTES.md, Scene 01 “The sound beneath the ash”.

Create a wide side-scrolling parallax background for the opening path in the Ashen Wastes.

Visual storytelling:
- abandoned supply sledges;
- a snapped warning bell or its visible remains;
- footprints that stop at an undisturbed patch of ash;
- distant ruined silhouettes;
- wind-scoured terrain and sparse debris;
- no visible explanation of the mystery.

Layer the scene into:
1. far background;
2. distant ruins/mountains;
3. middle-ground structures;
4. gameplay ground plane (separate from background);
5. optional foreground silhouettes.

The gameplay plane must remain clear and flat enough for platforming. Do not bake Kael, enemies, UI, or gameplay collision into the background. Keep the scene atmospheric but not so dark that silhouettes disappear. Provide separate layer exports and suggested parallax speeds as metadata, not painted into the image.
~~~

### 4.9 Khu định cư tạm thời

~~~text
ASSET ID: ENV_ASH_SETTLEMENT_KIT_001
SOURCE: CHAPTER_01_ASHEN_WASTES.md. Settlement name and exact architecture are TBD.

Create a modular side-view environment kit for a temporary survival settlement in the Ashen Wastes.

The settlement is functional, poor, and fragile rather than a grand fantasy town. Include:
- patched shelters;
- ration/supply station;
- water or heat storage equipment (keep the exact resource generic until narrative locks it);
- warning post;
- salvage tools and stacked scrap;
- simple defensive barriers;
- small personal objects that imply residents live here.

Create reusable pieces with consistent scale and lighting. Separate foreground props from building structures. Do not add named banners, faction symbols, readable signs, or a fixed settlement name. Avoid cozy cartoon village styling.
~~~

### 4.10 Props kể chuyện

~~~text
ASSET ID: PRP_ASH_[OBJECT]_001

Create one isolated environmental storytelling prop for the Ashen Wastes.

Object: [WARNING BELL / BROKEN SALVAGE SLEDGE / DAMAGED RECORD / SUPPLY COMPONENT / ASH-COVERED FOOTPRINT TRACE].

It should look physically worn and grounded in the ELYNDRA world. The object must communicate its use through shape and material, not through embedded text.

If two states are requested, create:
- intact/usable state;
- damaged/buried state.

For the warning bell, its visual motif should support a subtle sound/memory mystery. Do not draw magical runes, faction insignia, or an explanation of who owned it. Transparent background, side-view or gameplay-compatible angle, crisp pixel art.
~~~

### 4.11 Resonance Without Origin — hiệu ứng đầu tiên

~~~text
ASSET ID: VFX_RESONANCE_EARLY_001
SOURCE: CHAPTER_01_ASHEN_WASTES.md, first controlled manifestation.

Create a restrained pixel-art visual effect for Kael Varyn's first experience of Resonance Without Origin.

This is not a standard fireball, lightning blast, glowing aura, or powerful attack. It should feel like a missing memory briefly leaving an imprint:
- a faint displaced afterimage;
- a broken repeating waveform or interrupted rhythm;
- tiny fragments that appear and vanish;
- subtle cold silver/blue-violet accents against the ash palette;
- a slight visual discontinuity, as if one frame of reality is missing.

The effect must remain small and readable. It must not cover the character or enemy. Create separate transparent frames/layers, no background, no text. Avoid giant runes, magic circles, neon particles, or explosive beams.
~~~

### 4.12 UI icon và portrait

~~~text
ASSET ID: [UI_ICON_... or POR_...]

Create a pixel-art UI asset for ELYNDRA, matching the approved Art Bible.

For an icon:
- one object or symbol only;
- centered and readable at small size;
- strong silhouette;
- transparent background;
- no letters or labels;
- consistent outline and palette.

For a portrait:
- match the approved character model sheet exactly;
- consistent facial structure, hairstyle, clothing, and age impression;
- restrained expression suited to the character's current story state;
- transparent or explicitly specified neutral background;
- no text, frame, dialogue box, or UI decoration unless requested.

Do not create a faction crest or cosmological symbol unless its design has been approved in the source documents.
~~~

---

## 5. Thứ tự sản xuất khuyến nghị

Không tạo hàng trăm ảnh ngay từ đầu. Dùng một đợt nhỏ để khóa phong cách trước.

| Đợt | Nội dung | Mục tiêu |
|---|---|---|
| 0 | Art Bible + 3 style tests | Khóa pixel density, palette, camera |
| 1 | Kael model sheet + idle | Khóa nhân vật chính |
| 2 | Kael walk/run/basic attack/hit/death | Kiểm tra hoạt ảnh và pivot |
| 3 | 1 enemy cơ bản + animation | Kiểm tra tương phản nhân vật/quái |
| 4 | 1 elite enemy concept | Kiểm tra thiết kế đối thủ đặc biệt |
| 5 | Ashen Wastes tileset + parallax | Dựng màn chơi thử |
| 6 | Settlement kit + props | Kể chuyện môi trường |
| 7 | Resonance VFX + combat VFX | Tạo ngôn ngữ hiệu ứng |
| 8 | UI icons + portraits | Hoàn thiện giao diện |
| 9 | Mở rộng asset Chapter 01 | Chỉ làm sau khi kiểm thử trong Godot |

**Ưu tiên:** Kael → enemy cơ bản → tileset/ground → parallax → hoạt ảnh chiến đấu → elite → props → VFX → UI. Như vậy sớm có thể đưa vào Godot để đánh giá cảm giác hình ảnh thực tế.

---

## 6. Tài nguyên miễn phí có thể tận dụng

Các nguồn sau có thể giúp tiết kiệm thời gian cho prototype, tham khảo, UI, âm thanh hoặc một số vật thể nền. Không trộn asset khác phong cách vào bản phát hành cuối mà chưa recolor/chỉnh sửa.

| Nguồn | Có thể dùng cho | Lưu ý |
|---|---|---|
| [Kenney Assets](https://kenney.nl/assets) | Props, UI, môi trường, prototype | Nhiều pack dùng CC0; kiểm tra license của đúng pack trước khi dùng. |
| [itch.io — Free CC0 Pixel Art](https://itch.io/game-assets/tag-cc0/tag-pixel-art) | Sprite, tileset, background, UI, audio | Lọc CC0; mở trang từng asset và lưu license/credit. |
| [OpenGameArt](https://opengameart.org/) | Nhạc, SFX, tileset, sprite | Mỗi tác phẩm có thể dùng license khác nhau; phải kiểm tra từng trang. |
| [Lospec](https://lospec.com/) | Palette pixel art và tài liệu tham khảo | Kiểm tra điều kiện sử dụng của từng palette/tác giả. |
| [Pixelorama](https://orama-interactive.itch.io/pixelorama) | Chỉnh sprite, frame, palette, tileset | Công cụ mã nguồn mở, miễn phí; hữu ích để sửa asset sau PixelLab. |
| [LibreSprite](https://libresprite.github.io/) | Chỉnh pixel art và sprite sheet | Công cụ miễn phí/mã nguồn mở; kiểm tra bản phát hành phù hợp hệ điều hành. |

### Quy tắc bản quyền bắt buộc

- “Free download” không đồng nghĩa với “free for commercial use”.
- Ưu tiên CC0 hoặc license cho phép sử dụng thương mại và chỉnh sửa.
- Với CC-BY, phải lưu tên tác giả, nguồn và nội dung ghi công đúng yêu cầu.
- Không sử dụng asset có điều khoản cấm thương mại, cấm chỉnh sửa, hoặc không rõ nguồn.
- Không lấy nhân vật, logo, sprite sheet từ game thương mại khác.
- Tạo file `ASSET_LICENSES.md` ghi: tên asset, tác giả, URL, license, ngày tải, thay đổi đã thực hiện.
- PixelLab công bố gói miễn phí có giới hạn và điều kiện sử dụng thương mại riêng; hãy đọc lại điều khoản hiện hành trước khi phát hành game.

---

## 7. Tối ưu ngân sách miễn phí

### PixelLab

Trang PixelLab hiện công bố gói Free gồm:
- 40 lượt tạo nhanh;
- sau đó 5 lượt tạo chậm mỗi ngày, có thể tích lũy tối đa 20;
- tạo sprite/item/illustration tối đa 200×200 px;
- có các tính năng tạo, xoay, chỉnh sửa/inpainting và hoạt ảnh cơ bản;
- không bao gồm Map tools trong gói Free.

Giới hạn và quyền lợi có thể thay đổi. Không lãng phí lượt miễn phí cho hàng loạt biến thể ngẫu nhiên.

**Cách tiết kiệm lượt:**
1. Dùng AI Studio để đọc lore, viết brief, kiểm tra prompt và tạo danh sách asset trước.
2. Tạo một concept Kael duy nhất, sửa đến khi duyệt.
3. Dùng ảnh đã duyệt làm reference cho các lần tạo/animation sau.
4. Tạo từng hành động riêng, không tạo toàn bộ 20 trạng thái một lần.
5. Ưu tiên asset có thể tái sử dụng: Kael, enemy cơ bản, tileset nền, props.
6. Dùng Pixelorama/LibreSprite để chỉnh sửa thủ công thay vì regenerate chỉ vì lỗi nhỏ.
7. Dùng asset CC0 làm placeholder/prototype nếu cần, không giả làm art cuối cùng.

### Google AI Studio

Google AI Studio có thể dùng miễn phí cho một số hoạt động/model và hạn mức nhất định, nhưng không được mặc định rằng mọi model tạo ảnh, video hoặc API đều miễn phí. Trước mỗi lần tạo:
- kiểm tra model đang chọn;
- kiểm tra nhãn Free tier và giới hạn tài khoản;
- kiểm tra có yêu cầu billing/API key hay không;
- không bật dịch vụ tính phí nếu chưa được người dùng đồng ý.

Dùng AI Studio chủ yếu để điều phối, phân tích tài liệu, viết prompt, tạo manifest, kiểm tra chất lượng và lên kế hoạch; dùng PixelLab cho tác vụ pixel art chuyên biệt khi quyền lợi gói cho phép.

---

## 8. Cấu trúc file và quy tắc bàn giao Godot

Đề xuất thư mục (có thể điều chỉnh theo cấu trúc project thực tế):

~~~text
art/
  source/
    characters/
      kael/
    enemies/
    environments/
    props/
    weapons/
    vfx/
    ui/
  exports/
    characters/
    enemies/
    environments/
    props/
    weapons/
    vfx/
    ui/
  manifests/
    ASSET_MANIFEST.csv
    ASSET_LICENSES.md
    ART_REVISION_LOG.md
~~~

### Quy tắc tên file

Ví dụ:
- `CHR_KAEL_IDLE_001.png`
- `CHR_KAEL_WALK_001.png`
- `CHR_KAEL_BASIC_ATTACK_001.png`
- `ENM_ASH_HUSK_IDLE_001.png`
- `ENV_ASH_GROUND_A_001.png`
- `ENV_ASH_PARALLAX_FAR_001.png`
- `VFX_RESONANCE_EARLY_001.png`

### Manifest tối thiểu

Mỗi asset cần có:
- Asset ID;
- tên hiển thị;
- trạng thái: DRAFT / REVIEW / APPROVED / IN_GAME / REJECTED;
- nguồn brief;
- file path;
- kích thước ảnh;
- kích thước frame;
- số frame;
- frame order;
- pivot/baseline;
- hướng nhìn;
- nền trong suốt hay không;
- palette/version;
- license/source nếu là asset ngoài;
- ghi chú import Godot;
- người/AI duyệt và ngày duyệt.

### Điều kiện đưa vào game

Không đánh dấu APPROVED hoặc IN_GAME chỉ vì ảnh trông đẹp. Phải:
1. xem ở kích thước gameplay thật;
2. kiểm tra nền trong suốt;
3. kiểm tra frame/pivot;
4. kiểm tra animation loop;
5. thử import vào Godot 4.8;
6. xem trong scene thật với camera, ánh sáng, nền và nhân vật khác;
7. xác nhận không che telegraph/tương tác;
8. ghi kết quả vào manifest.

---

## 9. Checklist nghiệm thu mỗi đợt

- [ ] Đúng side-view 2D, không lệch sang top-down/isometric.
- [ ] Pixel sắc nét, không blur/anti-alias.
- [ ] Đúng palette và pixel density đã duyệt.
- [ ] Nhân vật giữ nguyên nhận diện qua mọi frame.
- [ ] Canvas, baseline, pivot nhất quán.
- [ ] Animation mượt, có anticipation/impact/recovery khi cần.
- [ ] Tile nối liền không lộ khe.
- [ ] Background không lấn át gameplay.
- [ ] VFX không che nhân vật hoặc đòn đánh.
- [ ] Không tự ý thêm lore, biểu tượng, chữ hoặc watermark.
- [ ] Đã ghi manifest và license.
- [ ] Đã thử trong Godot trước khi đánh dấu IN_GAME.

---

## 10. Tài liệu tham khảo và kiểm tra điều khoản

- PixelLab: https://www.pixellab.ai/
- PixelLab FAQ: https://www.pixellab.ai/docs/faq
- Google AI Studio: https://aistudio.google.com/
- Google AI tools/free usage overview: https://cloud.google.com/use-cases/free-ai-tools
- Kenney: https://kenney.nl/assets
- itch.io CC0 pixel-art assets: https://itch.io/game-assets/tag-cc0/tag-pixel-art
- OpenGameArt: https://opengameart.org/
- Lospec: https://lospec.com/
- Pixelorama: https://orama-interactive.itch.io/pixelorama
- LibreSprite: https://libresprite.github.io/

**Lưu ý:** Giá, hạn mức, model, tính năng và license có thể thay đổi. Luôn kiểm tra trang chính thức tại thời điểm tạo và phát hành.
