# PIXELRABBIT tests

## Static preflight (available in this build environment)

Run from this directory:

```bash
python preflight.py
```

This validates project resource paths, scene/resource load-step counts, PNG/JPEG decoding, source ZIP integrity, GDScript bracket/string balance and the prohibition on code-drawn artwork APIs. It does not parse GDScript with the Godot engine.

## Godot logic smoke test (requires Godot 4.7)

Run from the project root after importing the project once:

```bash
godot --headless --path . --script res://tests/logic_smoke_test.gd
```

It exercises board shape and dimensions, seven-bag uniqueness, independent board models, rotation, HOLD, hard drop, line clearing, score values and timeout winner rules. This test has been authored but could not be executed in this container because no Godot executable is installed.

## Manual in-engine checks still required

- Open the project in Godot 4.7 and wait for import to finish.
- Run the main scene and test the main menu, nickname setup, village, shop, chapter map, story, battle, pause, results, credits and ending.
- Test each input key, both board views, hold, line clears, item effects, target wins, timeout victory/defeat/draw and overflow.
- Verify save persistence after closing and reopening the game.
- Capture screenshots from the running Godot editor for the final submission.


## Chapter enemy animation checks

Run the chapter enemy preflight before opening Godot:

```bash
python tests/enemy_animation_preflight.py
```

This verifies the extracted SpriteFrames frame counts and resource paths for all five chapter opponents, Story Dialogue enemy-node paths, Chapter 4's Ice Golem scene, line-clear animation timing, and the skill feedback auto-hide timer.
