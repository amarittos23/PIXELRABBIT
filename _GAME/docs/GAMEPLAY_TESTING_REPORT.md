# PIXELRABBIT QA and Testing Report

## Current source changes

This pass was made against the owner-uploaded `PixelRabbit_Finished.zip`. It preserves the existing project assets, fonts, button textures, panel art, scenes and source archives. No cleanup candidates were deleted.

- Corrected a GDScript indentation/parser issue in the battle results screen.
- Fixed the Story Dialogue background loader: story screens now instantiate chapter `.tscn` backgrounds rather than attempting to cast background image textures to `PackedScene`.
- Replaced per-cell whole-piece cluster textures with individual square gem textures. Tetromino colors now match the supplied reference image: I cyan, J blue, L orange, O gold, S green, T purple, Z red. The single-cell artwork consists of individual 16×16 PNGs, scaled with nearest-neighbour filtering.
- Centered each 10×20 board in its chapter grid panel's measured playfield bounds and clipped child cells to the board view.
- Kept the existing seven-bag piece generation and collision-based board boundaries.
- Preserved the requested score table (Single 80, Double 160, Triple 200, Tetris 400), 180-second battle and chapter targets (1,500–3,500, increasing by 500).
- Preserved the existing shop, inventory, equip/loadout, player/bot skills, attack queue, chapter progression, pause overlay, results, rewards and ending flow. Repaired the shop's missing potion spritesheet reference by using the existing item icon texture node instead.
- Fixed settings save merging so keybinds and other settings survive loading older saves. Added a Pause/Resume keybind and wired customized keys into both pressed and held battle controls.
- Added a right-side Tutorial panel showing the current keybinds, scoring and battle rules; the tutorial contains sequential practice steps.
- Corrected the old README, audit and runtime checklist scoring references. Added a cleanup candidate report; files remain in the project.

## Static preflight

Run from the project root:

```bash
python tests/preflight.py
```

The current run reports:

- 471 `res://` references checked.
- 317 image assets decoded.
- 27 Godot scenes.
- 24 GDScript files.
- No missing referenced project resources detected by the static path scan.
- No TileMap/TileMapLayer nodes detected in the scene files.
- Required keybind persistence, tutorial panel, chapter background scene entries and block-image mappings passed static assertions.

**Result: STATIC PREFLIGHT PASS.** This checks file references, image readability, expected source entries and some syntax delimiters. It is not a substitute for Godot's parser or runtime.

## Godot runtime validation is still required

Godot 4.7 is not installed in this build environment, so the project could not be imported, parsed or launched here. The project has not been runtime-verified. After opening it in Godot 4.7, run:

```bash
godot --headless --path . --script res://tests/logic_smoke_test.gd
```

Then complete `tests/OWNER_RUNTIME_TEST_CHECKLIST.md`, especially chapter backgrounds, gameplay board alignment, block art, keyboard remapping, tutorial sequence, shop purchase/equip, battle skills, pause/resume, scoring, timer, results, rewards, save/load, ending and credits.

## Important limitations

- Static checks cannot prove that all scenes render correctly, animations play, sounds route correctly, input behaves as intended, or a battle can be completed.
- New block-color PNGs will be imported by Godot on first project scan.
- Cleanup candidates are listed separately and retained until the owner approves removal.
