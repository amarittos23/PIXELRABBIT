# PIXELRABBIT Asset Inventory

## Owner-supplied source archives

- `assets/source_archives/ASSETS_SET_original.zip` — preserved original asset bundle supplied by the owner; ZIP integrity check passed. It includes tile atlases, castle/cave PNGs, block/item sheets, Kenney audio/art collections, Hollowbit font files and Jana Ochse forest/snow TAR.GZ packs.
- `assets/source_archives/ANOTHER_ASSETS_original.zip` — second owner-supplied archive; ZIP CRC check passed. Contains the Almacén shop interior pack, kinoko's 20-monster sampler and `the_arplands.ogg` loopable music.
- `assets/source_archives/ASSETS_3_ADDITIONAL_original.zip` — third owner-supplied archive; ZIP CRC check passed and SHA-256 matches the uploaded ZIP. Contains Kenney Background Elements Redux and Cartography Pack, Pixor four-leaf clover sheet, and Elthen Ice Elemental sheet.
- `assets/characters/source/` — original Rabbitz, Pigchant, Mantiquest and Villian source sheets/reference art; original source ZIP packs are preserved.

## Imported and arranged game artwork

| Project path | Description |
|---|---|
| `assets/ui/pixelrabbit_logo.png` | Owner-supplied transparent PIXELRABBIT logo, RGBA 1344×756; used as the main-menu logo. |
| `assets/backgrounds/village_valley.png` | Shared valley/village background for menu, hub and supporting screens. |
| `scenes/backgrounds/chapter1_whispering_woods.tscn` | Separate image-layered composition using Kenney sky/hills and Jana Ochse forest canopy/flower sprites. |
| `scenes/backgrounds/chapter2_hollow_cave.tscn` | Cave composition using the owner-supplied `hollow_cave_mockup.png`. |
| `scenes/backgrounds/chapter3_forgotten_village.tscn` | Forgotten Village composition built from Kenney Background Elements Redux image layers, owner-supplied castle parts and backdrop. |
| `scenes/backgrounds/chapter4_frostfall_shrine.tscn` | Snow composition using Kenney sky/hills plus Jana Ochse snow-pine/rock crops. |
| `scenes/backgrounds/chapter5_dark_keep.tscn` | Dark Keep composition using Kenney castle/moon/cloud/tree layers and owner-supplied castle parts. |
| `assets/blocks/block_*.png` | Seven individual tetromino block images extracted from the supplied 20-texture block atlas and assigned separately by piece type. |
| `assets/blocks/block_wood.png` | Imported wood-texture image used as the board backing; not used as a tetromino. |
| `assets/ui/items/item_*.png` | Six separate shop item icons; the Lucky Clover uses Pixor's actual four-leaf clover sprite. Full source atlases/sheets are retained. |
| `assets/environment/` | Original castle/cave atlases, forest/snow crops, mockup and source tileset PNGs. |
| `assets/environment/shop/` | Individual 32×32 crops from k0mbuch.art's store interior tilesheet (floor, wall, counter, display case, register, shelves, fridge, crates and goods). |
| `assets/enemies/` | Frame-by-frame Moss Slime, Cave Wraith, Ruin Goblin and Ice Golem animations extracted from the user's supplied sprite sheets; VILLIAN remains the Chapter 5 boss. Original source sheets are retained in `assets/enemies/source_sheets/`. |
| `assets/audio/bgm/the_arplands.ogg` | CC0 loopable 8-bit exploration background music by LordZintick; played through a looping AudioStreamOggVorbis player. |
| `scenes/enemies/` | Four editable AnimatedSprite2D enemy scenes linked to chapter-specific SpriteFrames resources. |
| `assets/third_party/almacen_interior_k0mbuch/` | Full k0mbuch.art source tileset, mockup and bilingual license/readme. |
| `assets/third_party/free_pixel_monsters_kinoko/` | Full monster sampler sources, 64px/128px sprite variants, sprite sheets, JSON index, CSV and attribution/AI disclosure readme. |
| `assets/third_party/kenney_platformer_art_pixel/` | Kenney Platformer Art: Pixel source pack, including PNG tiles/tilesheets/backgrounds and CC0 License.txt. |

## Character animation inventory

| Character | Source frame sizes | SpriteFrames animations |
|---|---:|---|
| Rabbitz | 320×256 | idle (4), walk (6), jump (7), run (6), attack (12) |
| Pigchant | 256×256 | idle (8), walk (8) |
| Mantiquest | 256×256 | idle (4), talk (4) |
| Villian | 448×352 | idle (5), walk (8), run (6), jump (4), attack (6), hurt (4), death (5) |

Godot `SpriteFrames` resources are in `assets/characters/sprite_frames/`; extracted individual frame PNGs are in `assets/characters/frames/<character>/<animation>/`. Scene instances are in `scenes/characters/`. Original source artwork is retained separately.

## UI, font and audio assets

- `assets/ui/*.png` — title logo, main-menu image buttons and village destination signs.
- `assets/themes/pixelrabbit_theme.tres` — project-wide Hollowbit font theme.
- `assets/audio/sfx/` — 9 project-facing OGG files selected from the original Kenney UI, RPG and impact packs.
- `assets/audio/music_cues/` — short victory and defeat jingle cues selected from Kenney Music Jingles.
- `assets/audio/bgm/` — one continuous loopable exploration soundtrack (The Arplands, LordZintick, CC0).
- `assets/fonts/` — Hollowbit TTF/BMFont files and license/readme.
- `assets/third_party/kenney_ui_audio/` — 51 OGG UI audio assets plus license.
- `assets/third_party/kenney_rpg_audio/` — 51 OGG RPG audio assets plus license.
- `assets/third_party/kenney_impact_sounds/` — 130 OGG impact/footstep assets plus license.
- `assets/third_party/kenney_music_jingles/` — 85 OGG short jingle cues plus license; no looping BGM track was supplied.
- `assets/third_party/2drp_forest/` and `2drp_snow/` — Jana Ochse forest/snow tilesets and CC BY 4.0 notices.

## Editable scene entry points

- Pigchant shop interior: `scenes/ui/shop.tscn` now contains tiled wall/floor TextureRects, individual Sprite2D furniture/goods crops and the Pigchant character instance as direct scene nodes.
- Opponent sprites: `scenes/enemies/*.tscn` are editable AnimatedSprite2D scenes linked to per-enemy SpriteFrames resources; chapter story/map/battle code loads the matching chapter enemy.

- Main menu: `scenes/ui/main_menu.tscn` — background, original characters, logo image and six image TextureButtons are direct scene nodes.
- Character Animation Gallery: `scenes/previews/character_animation_gallery.tscn` — run with F6; use 1–4 to select a character and Left/Right to switch animations.
- Chapter scenes: `scenes/backgrounds/*.tscn` — each contains individually editable TextureRect layers.

## Provenance caution

The user-supplied castle/cave/block/item atlases do not have individual creator/license notes in the ZIP. They are retained as owner-provided source artwork, but their redistribution status must be confirmed before public release. The original character packs similarly do not contain standalone license certificates in the recovered archive; preserve the owner's attribution and confirm creator/distribution rights.


## 2026-12-08 upload reconciliation

`ANOTHER ASSETS.zip` was re-uploaded and its SHA-256 matches `assets/source_archives/ANOTHER_ASSETS_original.zip`; no duplicate extraction was made. Its shop tileset, monster sampler and The Arplands music remain integrated. See `docs/ASSET_UPLOAD_RECEIPT_2026-12-08.md`.


## Third asset bundle integration — 2026-12-08

- `assets/source_archives/ASSETS_3_ADDITIONAL_original.zip` preserves the full user upload; uploaded and preserved copy SHA-256: `c02f82bca1f5ed0f830a1b0d7cfede10f7911833c38b5673ca2c0556a7409841`.

- `assets/third_party/kenney_background_elements_redux/` contains the Background Elements Redux backgrounds, individual sprites and CC0 source license. Chapter 3 and Chapter 5 backgrounds now use separate scene-authored TextureRect layers from this pack alongside existing owner-provided castle pieces.
- `assets/third_party/kenney_cartography_pack/` contains Cartography Pack PNG map icons, parchment textures and CC0 source license. `scenes/ui/adventure_map.tscn` now uses parchment and scene-authored compass, landmark and route image nodes.
- `assets/enemies/ice_elemental_sheet_original.png` is the preserved source sheet; `assets/enemies/ice_elemental_frames/` contains extracted 32×32 frames, and `assets/enemies/ice_elemental_frames.tres` contains seven native SpriteFrames animations.
- `assets/ui/items/clover_8_sides_sheet_original.png` is the preserved source sheet; `assets/ui/items/clover_frames/` contains 64 extracted 32×32 frame PNGs and `assets/ui/items/clover_sprite_frames.tres` contains eight directional spin animations.
- `assets/ui/items/clover_8_sides_sheet_original.png` is the preserved source; `assets/ui/items/clover_frames/` contains 64 extracted frames; `assets/ui/items/clover_sprite_frames.tres` contains eight spin-direction animations.


## Additional sprite animation inventory

- `assets/ui/items/clover_sprite_frames.tres` — eight directional spin animations, each made from eight original 32×32 frames.
- `assets/enemies/ice_elemental_frames.tres` — Idle, Move, Sleep, Attack, Jump, Damage, Death. The extracted row grouping is documented in `docs/ASSET_UPLOAD_RECEIPT_2026-12-08_BATCH3.md`.


## Chapter enemy animation update — 2026-12-10

See `ENEMY_ANIMATION_INVENTORY.md` for the extracted frame counts, animation names, story/battle wiring and validation steps.
