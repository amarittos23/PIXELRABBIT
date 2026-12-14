# PIXELRABBIT Build Status — 2026-12-10

## Current deliverable

The latest archive is `PixelRabbit_Enemy_Animations_Connected.zip` (project folder inside: `PixelRabbit_Finished/`).

Editable Godot 4.7 source project for owner-side import and runtime testing. The project contains the original owner-supplied logo and character assets, original character SpriteFrames, editable image-based scenes, imported licensed asset packs, battle systems, audio, save data logic and documentation.

## Latest static preflight

Run from the `PixelRabbit/` project root:

```bash
python tests/preflight.py
```

Latest output:

- **610** `res://` resource references checked; no missing paths.
- **437** PNG/JPG images decoded successfully.
- **29** Godot `.tscn` scenes.
- **26** GDScript files.
- **10** SpriteFrames resources, including the four chapter enemy animation resources.
- **1** logic smoke-test script prepared for owner-side execution.
- Original owner upload archives are preserved in `assets/source_archives/`.
- Static checks report no missing `res://` paths, required original character animation names are present, scene/resource load-step counts are consistent, and no GDScript drawing APIs are used for artwork.
- Result: `PREFLIGHT PASS`.

This is a static file/resource check only. It does not invoke Godot's own parser/import pipeline or prove runtime behavior.

## Latest asset integration — ASSETS 3 additional.zip

- Kenney Background Elements Redux and Cartography Pack extracted with CC0 license files.
- Chapter 3 and Chapter 5 have distinct image-layer scene compositions.
- Adventure Map has a parchment base and editable compass, routes, map landmarks, bridge and flag artwork.
- Pixor's four-leaf clover sheet is preserved; 64 individual 32×32 frame PNGs and eight directional spin animations are installed. Shop Card 6 uses the animated clover.
- Elthen Ice Elemental source sheet is preserved; extracted frame PNGs and seven advertised SpriteFrames animations (Idle, Move, Sleep, Attack, Jump, Damage, Death) are installed and used by the enemy scene.
- New source archive SHA-256 matches the preserved `assets/source_archives/ASSETS_3_ADDITIONAL_original.zip`.

## Implemented project scope

- Main menu with the official transparent logo, image TextureButtons, hover/press states, scene-authored animation tracks and original Rabbitz/Pigchant scenes.
- First-launch nickname screen, validation and `user://pixelrabbit_save.json` persistence with defaults/corrupt-data recovery.
- Village exposes exactly two destinations: Pigchant's Shop and Adventure Map.
- Dedicated image-backed shop interior, six item illustrations, purchases, inventory and three equipment slots.
- Five chapter scenes with distinct image-layer backgrounds, chapter map, lock/completion states and Mantiquest story introductions.
- Original Rabbitz, Pigchant, Mantiquest and Villain assets with required SpriteFrames animations; animation preview gallery included.
- Moss Slime, Cave Wraith, Ruin Goblin and Ice Golem use extracted frame-by-frame SpriteFrames animations; VILLIAN remains the Chapter 5 boss.
- Two independent Tetris board models and image-texture board views; seven tetrominoes, bag randomizer, movement, rotation/kicks, soft/hard drop, HOLD/NEXT, locking, clearing and overflow.
- AI chooses placements on its own board; scoring, timer, chapter targets, sequential attacks and score-only victory rules are implemented.
- Six data-driven items with charges, durations, cooldowns, effects and equipment persistence.
- Tutorial, Settings, Battle Pause, Results, separate Rewards, Ending and Credits scenes.
- The Arplands looping adventure track, Kenney SFX/result cues and saved music/SFX settings.
- Asset inventory, missing-assets report, source/credit/license docs, upload receipts, editing guide, logic smoke test and owner runtime checklist.

## Remaining items before a public/release build

- Owner-side Godot 4.7 import/runtime testing, bug fixes and screenshots of the actual running screens.
- Visual adjustment based on actual viewport rendering and owner runtime feedback.
- Godot 4.7 runtime import/parser and in-engine animation playback still require owner-side testing.
- Optional: add further area-specific music tracks. One loopable adventure theme and sound cues are currently integrated.
- Confirm rights to redistribute owner-supplied source atlases that had no separate license document.

## Runtime testing

Godot is not installed in this build environment. Runtime import/startup, parser checks, rendered layout, input, animation, audio, save/load and gameplay have not been executed here. The owner will use `tests/OWNER_RUNTIME_TEST_CHECKLIST.md` and run `tests/logic_smoke_test.gd` inside Godot 4.7. Only mark those tests passed after they are actually run.

## 2026-12-08 — owner-editable package

- Rebuilt package as `PIXELRABBIT_Godot_4.7_EDITABLE_OWNER_WRITABLE.zip`.
- Set every ZIP file entry to owner/group-writable Unix mode and every directory to owner-writable/traversable mode.
- Confirmed no entry has the DOS Read-only bit and ZIP integrity check passed.
- Added `MAKE_PROJECT_EDITABLE.bat`, `MAKE_PROJECT_EDITABLE.ps1` and `tests/check_writable.py` so owner can clear/verify Read-only flags after extraction.
- Static preflight now checks that source paths are owner-writable.
- Latest static preflight: 610 resource references, 437 decoded images, 29 scenes, 26 GDScript files; PASS. The separate enemy animation preflight also passes.
- Godot runtime import/parse/gameplay testing is still reserved for the owner; the Godot executable is unavailable in this environment.

## Follow-up fixes — 2026-12-08

Battle Mode pause-signal typing and Select Level chapter selection have been hardened in `scripts/gameplay/battle_arena.gd`, `scripts/ui/battle_pause.gd` and `scripts/ui/adventure_map.gd`. See `docs/MASTER_PROMPT_AUDIT.md` and `docs/GAMEPLAY_TESTING_REPORT.md` for the change record. Godot parser/runtime verification remains pending; do not treat the code corrections as a completed runtime test.


## 2026-12-10 — chapter enemy animation integration

- Replaced the static Moss Slime, Cave Wraith and Ruin Goblin battle SpriteFrames with frame-by-frame animations extracted from the user's supplied sprite sheets.
- Added the user's Ice Golem sprite sheet as Chapter 4's active enemy animation resource; VILLIAN remains Chapter 5's boss.
- Chapter 3's supplied goblin sheet has no dedicated attack row, so the side-view knife frames are used for its attack animation.
- Corrected Story Dialogue's nested enemy node paths and fitted the chapter enemy previews to their card panels.
- Changed Chapter 4's displayed enemy name to Ice Golem.
- Line-clear attacks now wait for the active attack/hurt animation duration before returning sprites to idle.
- Skill-use feedback now auto-hides after 1.25 seconds.
- Added `tests/enemy_animation_preflight.py`; it and `tests/preflight.py` both pass.
- Godot 4.7 runtime parser/import/playback testing remains pending because the engine is unavailable in this environment.
