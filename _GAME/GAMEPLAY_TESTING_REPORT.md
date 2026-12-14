# PIXELRABBIT QA and Testing Report

## Static preflight completed

Run from `PixelRabbit/`:

```bash
python tests/preflight.py
```

Latest static result:

| Check | Result |
|---|---|
| Source archive ZIP integrity | PASS — owner source archives retained in `assets/source_archives/` |
| Resource path references | PASS — 533 `res://` references, no missing paths |
| PNG/JPG decoding | PASS — 1,674 images |
| Godot scenes | PASS — 30 `.tscn` files |
| GDScript files | PASS — 23 `.gd` files |
| SpriteFrames resources | PASS — 6 (four original characters, Ice Elemental and Lucky Clover) |
| Required original character animations | PASS — required named animations found |
| Ice Elemental actions | PASS — Idle, Move, Sleep, Attack, Jump, Damage, Death |
| Lucky Clover directions | PASS — eight directional spin animations |
| Duplicate function scan | PASS |
| Scene/resource load-step checks | PASS |
| GDScript delimiter/string scan | PASS |
| No code-drawn artwork API scan | PASS |
| Logo/image asset checks | PASS |
| Score/item configuration checks | PASS |
| HP-based victory-system scan | PASS — victory is score-based |
| Pause/Rewards/enemy/gallery/background scene checks | PASS |

**Result: PREFLIGHT PASS.** This is a static file/resource check only. It does not run Godot's own parser/import/render pipeline.

## Logic smoke test prepared — owner to execute

Run inside Godot 4.7 from the project directory:

```bash
godot --headless --path . --script res://tests/logic_smoke_test.gd
```

The owner should confirm its output in Godot and report any failures.

## Godot runtime testing

Not performed in this build environment because the Godot executable is not installed. The owner will test project import/startup, rendered scenes, navigation, character animation playback, both Tetris boards, AI, scoring, timer, items, save/load, audio, progression, and editor editability. Do not mark any runtime checklist item passed until it has actually been run in Godot 4.7.

## Owner testing order

Use `tests/OWNER_RUNTIME_TEST_CHECKLIST.md`. Capture screenshots of each major screen during this pass and record any parser/runtime error with the complete Output panel message and reproduction steps.


## Chapter enemy animation integration — 2026-12-10

The new static enemy-animation preflight passed. It verifies all extracted frame counts, every referenced PNG path, each enemy scene's SpriteFrames link, the five story opponent node paths, the Chapter 4 Ice Golem connection, full animation-duration waits on line clears, and the skill feedback auto-hide timer.

Run:

```bash
python tests/enemy_animation_preflight.py
python tests/preflight.py
```

Both checks pass in the build environment. Godot 4.7 is not installed here, so importing the new `.tres` resources, GDScript parsing, rendered preview alignment and actual animation playback still need to be checked in the Godot editor/runtime.
