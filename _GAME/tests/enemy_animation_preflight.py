#!/usr/bin/env python3
"""Static checks for the four user-supplied PIXELRABBIT chapter enemy sheets."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
ERRORS = []

EXPECTED = {
    "moss_slime_frames.tres": {
        "idle": 8, "walk": 8, "run": 7, "attack": 8, "jump": 8,
    },
    "cave_wraith_frames.tres": {
        "idle": 6, "walk": 7, "run": 7, "attack": 9,
    },
    "ruin_goblin_frames.tres": {
        "idle": 6, "back": 6, "walk": 12, "attack": 6,
    },
    "ice_golem_frames.tres": {
        "idle": 4, "walk": 5, "attack": 4, "hurt": 2, "death": 5,
    },
}

ENEMY_SCENES = {
    "moss_slime.tscn": "moss_slime_frames.tres",
    "cave_wraith.tscn": "cave_wraith_frames.tres",
    "ruin_goblin.tscn": "ruin_goblin_frames.tres",
    "ice_elemental.tscn": "ice_golem_frames.tres",
}

for resource_name, expected_animations in EXPECTED.items():
    path = ROOT / "assets" / "enemies" / resource_name
    if not path.exists():
        ERRORS.append(f"Missing SpriteFrames resource: {resource_name}")
        continue
    text = path.read_text(encoding="utf-8")
    animation_blocks = {}
    for match in re.finditer(
        r'\{\s*"frames": \[(.*?)\],\s*"loop": (?:true|false|0|1),\s*"name": &"([^"]+)"',
        text,
        re.S,
    ):
        animation_blocks[match.group(2)] = match.group(1)
    for anim_name, expected_count in expected_animations.items():
        if anim_name not in animation_blocks:
            ERRORS.append(f"{resource_name} is missing animation '{anim_name}'")
            continue
        actual_count = len(re.findall(r'"texture": ExtResource\(', animation_blocks[anim_name]))
        if actual_count != expected_count:
            ERRORS.append(
                f"{resource_name}:{anim_name} has {actual_count} frames; expected {expected_count}"
            )

    for resource_path in re.findall(r'path="res://([^"]+)"', text):
        if not (ROOT / resource_path).is_file():
            ERRORS.append(f"{resource_name} references missing file: res://{resource_path}")

for scene_name, resource_name in ENEMY_SCENES.items():
    path = ROOT / "scenes" / "enemies" / scene_name
    if not path.exists() or resource_name not in path.read_text(encoding="utf-8"):
        ERRORS.append(f"{scene_name} is not connected to {resource_name}")

story_script = (ROOT / "scripts" / "ui" / "story_dialogue.gd").read_text(encoding="utf-8")
story_scene = (ROOT / "scenes" / "ui" / "story_dialogue.tscn").read_text(encoding="utf-8")
for node in range(1, 6):
    path = f"TextureRect/ChapterOpponent{node}" if node < 5 else "TextureRect/ChapterBoss"
    if f'"{path}"' not in story_script:
        ERRORS.append(f"Story Dialogue does not point to nested enemy node: {path}")
    if f'name="ChapterOpponent{node}"' not in story_scene and node < 5:
        ERRORS.append(f"Story Dialogue scene is missing ChapterOpponent{node}")
if 'name="ChapterBoss"' not in story_scene:
    ERRORS.append("Story Dialogue scene is missing ChapterBoss")

chapter_data = (ROOT / "scripts" / "core" / "chapter_data.gd").read_text(encoding="utf-8")
if '"Ice Golem"' not in chapter_data:
    ERRORS.append("Chapter 4 is not named Ice Golem in ChapterData")
if "ice_golem_frames.tres" not in (ROOT / "scenes" / "enemies" / "ice_elemental.tscn").read_text(encoding="utf-8"):
    ERRORS.append("Chapter 4 scene is not connected to the supplied Ice Golem frames")

battle = (ROOT / "scripts" / "gameplay" / "battle_arena.gd").read_text(encoding="utf-8")
if "_sprite_animation_duration(attacker, \"attack\")" not in battle:
    ERRORS.append("Line-clear attack does not wait for the full attack animation")
if "_sprite_animation_duration(defender, hurt_animation)" not in battle:
    ERRORS.append("Line-clear response does not wait for the full hurt animation")
if "_tick_feedback(delta)" not in battle or "feedback_label.visible = false" not in battle:
    ERRORS.append("Skill feedback does not auto-hide")

if ERRORS:
    print("ENEMY ANIMATION PREFLIGHT FAILED:")
    for error in ERRORS:
        print(" -", error)
    sys.exit(1)

print("ENEMY ANIMATION PREFLIGHT PASS")
for name, animations in EXPECTED.items():
    print(f" - {name}: " + ", ".join(f"{key}={count}" for key, count in animations.items()))
