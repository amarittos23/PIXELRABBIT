# PIXELRABBIT — Godot 4.7 editable project

PIXELRABBIT is a 1280×720 2D pixel-art fantasy adventure with a two-board Tetris score-race battle. The project is built from imported PNG/OGG/TTF assets, Godot scenes, SpriteFrames resources and GDScript gameplay logic. It does not use GDScript drawing functions or procedural visual artwork.

## Open the project

1. Extract this ZIP.
2. In Godot Project Manager, choose **Import**.
3. Select `PixelRabbit/project.godot`.
4. Let Godot import the images, sounds and font resources.
5. Open the project and press **F5** to run the main menu.

The project is configured for Godot 4.7, a 1280×720 viewport, nearest-neighbour filtering and the GL Compatibility renderer.

## Edit the artwork in Godot

The scene tree intentionally contains real image nodes so the 2D editor is not an empty canvas:

- `scenes/ui/main_menu.tscn` contains the owner-supplied logo, valley background, Rabbitz and Pigchant instances, and six editable `TextureButton` nodes.
- `scenes/ui/shop.tscn` now has an editable tiled shop wall/floor plus Sprite2D nodes for shelves, fridge, display cases, counter, register, crates and goods, all sourced from the k0mbuch.art tileset.
- `scenes/enemies/` contains separate editable Sprite2D scenes for chapter opponent artwork; the corresponding PNGs are in `assets/enemies/`.
- Every UI scene contains a `BackgroundArtwork` `TextureRect` and its scene-authored character where relevant.
- `scenes/backgrounds/` contains five separate chapter compositions. Open each `.tscn` and select its individual `TextureRect` image layers to move, resize, replace or reorder them.
- `scenes/characters/` contains the four original `AnimatedSprite2D` instances.
- `scenes/previews/character_animation_gallery.tscn` is a preview scene. Run it with F6. Press 1–4 to select Rabbitz, Pigchant, Mantiquest or Villian, then Left/Right to switch that character's animation.
- `scenes/previews/asset_library_gallery.tscn` displays editable block and item TextureRect resources in one scene.

### Change a background, button or item image

1. Open the relevant scene in the Godot editor.
2. Select the `TextureRect`, `TextureButton` or `Sprite2D` node in the Scene dock.
3. Replace its Texture in the Inspector, or edit the PNG file under `assets/` in an external pixel-art editor.
4. Keep character art in RGBA PNG format and use nearest-neighbour filtering for pixel-art assets.

The `assets/third_party/` and `assets/environment/` folders keep the source atlases and tile sheets; individual extracted images are stored in `assets/blocks/`, `assets/ui/items/` and `assets/backgrounds/`.

### Change a character animation

1. Open `scenes/characters/rabbitz.tscn`, `pigchant.tscn`, `mantiquest.tscn` or `villian.tscn`.
2. Select the `AnimatedSprite2D` node.
3. In the SpriteFrames panel, choose an animation, add/reorder frames, adjust its FPS and loop setting.
4. The editable `.tres` resources are in `assets/characters/sprite_frames/`; the PNG frames are in `assets/characters/frames/<character>/<animation>/`.
5. Preserve the untouched source sheets and original ZIPs in `assets/characters/source/`.

## Game flow

Main Menu → Nickname Setup → Greenhaven Village → either Pigchant's Shop or the Adventure Map → Mantiquest story introduction → two-board Tetris battle → victory/defeat/draw results → separate reward screen on victory → retry or next chapter → final ending.

The village hub has exactly two destinations: Pigchant's Shop and the Adventure Map.

## Controls

| Key | Action |
|---|---|
| A / Left Arrow | Move left |
| D / Right Arrow | Move right |
| W / Up Arrow / X | Rotate clockwise |
| S / Down Arrow | Soft drop |
| Space | Hard drop |
| C | Hold current piece |
| 1 / 2 / 3 | Use equipped battle item |
| Escape | Pause / resume (default; customizable in Settings) |

Open **Settings → Keybinds** to reassign movement, rotation, drops, hold, three skill slots and pause. The Tutorial screen includes a live key list on the right and a short board-practice sequence. Keybind changes are saved and restored when the game restarts.

## Battle rules

- Two independent 10×20 boards with seven tetrominoes and a shuffled seven-bag randomizer. Each cell is rendered from a single-square PNG, not a whole-piece/tile atlas; the I/J/L/O/S/T/Z colors match the supplied cyan/blue/orange/gold/green/purple/red reference.
- AI evaluates rotations and placements against a simulated board.
- Single 80, Double 160, Triple 200, Tetris 400.
- Three-minute battle timer.
- First side to reach the chapter score target wins; otherwise higher score at expiry wins; equal score is a draw.
- Player board overflow is defeat; bot board overflow is victory.
- Victory is score-based only; no HP system is used.
- Each cleared line queues one sequential character attack animation.

## Items

Six items are data-driven in `scripts/core/item_catalog.gd`. Names, shop prices, image paths, cooldown, effect duration, score changes and stacking rules are stored together. All six have individual imported PNG icons. Lucky Clover uses Pixor's true four-leaf clover SpriteFrames animation; five other icons are imported/cropped PNGs from the supplied item atlas.

## Save data

Save file: `user://pixelrabbit_save.json`. It stores nickname, currency, chapter unlocks/completions, inventory, three equipment slots, results, audio/display preferences and custom keybinds. Missing/corrupt JSON is recovered with defaults. New Game resets run progression but preserves settings.

## Audio and font

Kenney UI, RPG and impact OGGs are integrated for button, purchase, menu, line-clear and impact sounds. The uploaded `the_arplands.ogg` (LordZintick, CC0) plays as a looping adventure background track through `AudioManager`; Kenney sound effects and victory/defeat cues are integrated. Additional location-specific tracks are optional polish. Victory/defeat jingles remain separate cues. Hollowbit by fcidade is configured as the project theme font; see `assets/fonts/LICENSE.txt` and do not distribute the font files separately from the game project/build.

## Asset credits and licenses

See `CREDITS.md`, `ASSET_CREDITS.md`, `LICENSES.md`, `SOURCES.md`, `MISSING_ASSETS.md` and `docs/MASTER_PROMPT_AUDIT.md`. The third upload and its Kenney CC0, Pixor CC0 and Elthen source notes are documented in `docs/ASSET_UPLOAD_RECEIPT_2026-12-08_BATCH3.md`. The user-supplied ASSETS SET archive is preserved at `assets/source_archives/ASSETS_SET_original.zip`. The archive's forest/snow tile packs include Jana Ochse's CC BY 4.0 notices, and Kenney packs include CC0 notices. The supplied castle/cave/item/block atlases did not contain individual creator/license notes; this uncertainty is documented.

## Validation and runtime testing

Static preflight:

```bash
python tests/preflight.py
```

Godot logic smoke test (run from this project directory with Godot 4.7):

```bash
godot --headless --path . --script res://tests/logic_smoke_test.gd
```

The current build environment does not have the Godot executable, so it has not been imported or run in-editor here. Use `tests/OWNER_RUNTIME_TEST_CHECKLIST.md` and `GAMEPLAY_TESTING_REPORT.md` for the owner runtime pass. Do not consider static checks a substitute for runtime QA.

## File permissions — keep the project editable

The distributed ZIP uses write-enabled file permissions and does not set the ZIP/DOS Read-only flag. On Windows, run `MAKE_PROJECT_EDITABLE.bat` or `MAKE_PROJECT_EDITABLE.ps1` from beside the extracted `PixelRabbit` folder if an extractor adds Read-only flags. The helper clears those flags recursively. Run `python tests/check_writable.py` to verify the extracted project; run `python tests/check_writable.py --fix` on Linux/macOS to restore owner write permission.

Do not edit generated files inside `.godot/`; those are Godot import/cache outputs. Edit original source PNGs, OGGs, fonts, `.tscn` scenes, `.tres` SpriteFrames resources and `.gd` scripts in the project folders.


## Latest gameplay UI update

See `docs/GRID_NAMEPLATES_AND_STORY_DIALOGUE.md` for the exact-cell rendering, per-chapter player/enemy nameplates, and chapter/ending dialogue flow added in the latest continuation patch.


## Chapter enemy animations

See `ENEMY_ANIMATION_INVENTORY.md` for the five chapter enemies, extracted SpriteFrames actions, line-clear animation behavior and validation steps.
