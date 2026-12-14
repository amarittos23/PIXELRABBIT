# Chapter Enemy Animation Inventory

The four user-supplied sprite sheets are preserved in `assets/enemies/source_sheets/` and their extracted frames are stored beside the corresponding SpriteFrames resources.

| Chapter | Enemy | SpriteFrames resource | Actions |
|---|---|---|---|
| 1 — Whispering Woods | Moss Slime | `assets/enemies/moss_slime_frames.tres` | Idle (8), Walk (8), Run (7), Attack (8), Jump (8) |
| 2 — Hollow Cave | Cave Wraith | `assets/enemies/cave_wraith_frames.tres` | Idle (6), Walk (7), Run (7), Attack (9) |
| 3 — Forgotten Village | Ruin Goblin | `assets/enemies/ruin_goblin_frames.tres` | Idle (6), Back (6), Walk (12), Attack (6) |
| 4 — Frostfall Shrine | Ice Golem | `assets/enemies/ice_golem_frames.tres` | Idle (4), Walk (5), Attack (4), Hurt (2), Death (5) |
| 5 — Dark Keep | VILLIAN | Existing character SpriteFrames | Existing actions retained |

## Battle behavior

- A line clear queues one attack for each cleared row.
- The attacker plays its `attack` animation.
- The defender plays `damage` or `hurt` when available; otherwise the existing recoil and red hit-flash effect is used.
- The battle waits for the active animation duration before returning both sprites to `idle`.
- The Chapter 3 source sheet does not contain a dedicated attack strip, so its side-view knife frames are used for the attack animation.
- Skill-use messages remain temporary and auto-hide after 1.25 seconds.

## Story and preview wiring

- Story Dialogue selects the correct chapter enemy from the nested `TextureRect` enemy-card nodes.
- Chapter 1–5 story backgrounds and enemy selections remain chapter-driven.
- Chapter 4 is displayed as **Ice Golem** to match the supplied sprite sheet.
- Adventure Map enemy previews use centered, fitted sprite transforms.

## Validation status

- `tests/enemy_animation_preflight.py` — PASS.
- `tests/preflight.py` — PASS.
- Godot 4.7 runtime import/parser and in-engine animation playback still require owner-side testing; Godot is not installed in the build environment.
