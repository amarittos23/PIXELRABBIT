from pathlib import Path
from PIL import Image
import os, re, stat, sys, zipfile

ROOT = Path(__file__).resolve().parents[1]
ERRORS = []
CHECKED_REFS = 0

SOURCE_SUFFIXES = {".gd", ".tscn", ".tres", ".godot", ".cfg"}


def read(path: Path) -> str:
    return path.read_text(errors="replace") if path.exists() else ""


def check_delimiters(source: str):
    stack = []
    quote = None
    triple_quote = None
    escaped = False
    pairs = {')': '(', ']': '[', '}': '{'}
    triple_single = chr(39) * 3
    triple_double = chr(34) * 3
    for line_no, line in enumerate(source.splitlines(), 1):
        index = 0
        while index < len(line):
            if triple_quote is not None:
                closing = line.find(triple_quote, index)
                if closing < 0:
                    index = len(line)
                    break
                index = closing + 3
                triple_quote = None
                continue

            char = line[index]
            if quote is not None:
                if escaped:
                    escaped = False
                elif char == chr(92):
                    escaped = True
                elif char == quote:
                    quote = None
                index += 1
                continue

            if line.startswith(triple_double, index) or line.startswith(triple_single, index):
                triple_quote = line[index:index + 3]
                index += 3
                continue
            if char == '#':
                break
            if char in (chr(39), chr(34)):
                quote = char
            elif char in '([{':
                stack.append((char, line_no, index + 1))
            elif char in ')]}':
                if not stack or stack[-1][0] != pairs[char]:
                    return f'unmatched {char} at line {line_no}, column {index + 1}'
                stack.pop()
            index += 1
        if quote is not None:
            return f'unclosed {quote} string at end of line {line_no}'
    if triple_quote is not None:
        return f'unclosed multiline {triple_quote} string'
    if stack:
        char, line_no, column = stack[-1]
        return f'unclosed {char} opened at line {line_no}, column {column}'
    return None


# Project paths must remain editable.
for path in [ROOT, *ROOT.rglob("*")]:
    if ".godot" in path.parts:
        continue
    try:
        if not (path.stat().st_mode & stat.S_IWUSR) or not os.access(path, os.W_OK):
            ERRORS.append(f"Project path is not owner-writable: {path.relative_to(ROOT) if path != ROOT else '.'}")
    except OSError as exc:
        ERRORS.append(f"Cannot inspect write permissions for {path}: {exc}")

# Validate resource paths in source files only (ignore regenerable .godot cache).
for path in ROOT.rglob("*"):
    if not path.is_file() or path.suffix not in SOURCE_SUFFIXES or ".godot" in path.parts:
        continue
    source = read(path)
    for match in re.findall(r'res://([^"\n]+)', source):
        relative = match.rstrip("),;] ")
        CHECKED_REFS += 1
        if not (ROOT / relative).exists():
            ERRORS.append(f"Missing resource reference in {path.relative_to(ROOT)}: res://{relative}")
    if path.suffix == ".gd":
        delimiter_error = check_delimiters(source)
        if delimiter_error:
            ERRORS.append(f"GDScript delimiter error in {path.relative_to(ROOT)}: {delimiter_error}")
        if re.search(r"\bfunc\s+_draw\b|\bdraw_(rect|texture|line|circle|string)\s*\(", source):
            ERRORS.append(f"Code-drawn artwork API found in {path.relative_to(ROOT)}")
        if "Image.create(" in source or "ImageTexture.create_from_image" in source:
            ERRORS.append(f"Procedurally generated texture found in {path.relative_to(ROOT)}")

# Verify image readability.
image_count = 0
for path in ROOT.rglob("*"):
    if not path.is_file() or ".godot" in path.parts or path.suffix.lower() not in {".png", ".jpg", ".jpeg", ".webp"}:
        continue
    try:
        with Image.open(path) as image:
            image.verify()
        image_count += 1
    except Exception as exc:
        ERRORS.append(f"Unreadable image asset {path.relative_to(ROOT)}: {exc}")

# Critical screens and systems.
required_files = [
    "project.godot",
    "scripts/core/game_state.gd",
    "scripts/core/chapter_data.gd",
    "scripts/gameplay/tetris_board.gd",
    "scripts/gameplay/board_view.gd",
    "scripts/gameplay/score_rules.gd",
    "scripts/gameplay/battle_arena.gd",
    "scripts/ui/tutorial.gd",
    "scripts/ui/settings.gd",
    "scripts/ui/story_dialogue.gd",
    "scripts/ui/battle_results.gd",
    "scenes/gameplay/battle_arena.tscn",
    "scenes/ui/tutorial.tscn",
    "scenes/ui/settings.tscn",
    "scenes/ui/story_dialogue.tscn",
    "scenes/ui/battle_results.tscn",
    "scripts/ui/defeat.gd",
    "scripts/ui/victory.gd",
    "scenes/ui/defeat.tscn",
    "scenes/ui/victory.tscn",
]
for rel in required_files:
    if not (ROOT / rel).exists():
        ERRORS.append(f"Required project file is missing: {rel}")

score_rules = read(ROOT / "scripts/gameplay/score_rules.gd")
for expected in ["1: 80", "2: 160", "3: 200", "4: 400"]:
    if expected not in score_rules:
        ERRORS.append(f"Line clear scoring is missing {expected}")

board_view = read(ROOT / "scripts/gameplay/board_view.gd")
battle = read(ROOT / "scripts/gameplay/battle_arena.gd")
board = read(ROOT / "scripts/gameplay/tetris_board.gd")
for piece in ["I_cyan", "J_blue", "L_orange", "O_gold", "S_green", "T_purple", "Z_red"]:
    rel = f"assets/blocks/block_{piece}.png"
    if not (ROOT / rel).exists():
        ERRORS.append(f"Missing single-cell piece artwork: {rel}")
    if rel not in board_view:
        ERRORS.append(f"Board view does not use supplied piece artwork: {rel}")
if "colors/tile_" in board_view or "TILE_TEXTURES" in board_view or "TILE_TEXTURES" in battle:
    ERRORS.append("Gameplay still uses the old full-piece tile images as single board cells")
if "COLOR_INDEX_BY_PIECE" not in board or "color_index_for_piece" not in board:
    ERRORS.append("Tetromino colors must be fixed by shape to match the reference image")

# No TileMap/TileSet nodes: board pieces are separate editable image cells.
for scene in ROOT.rglob("*.tscn"):
    if ".godot" in scene.parts:
        continue
    scene_text = read(scene)
    if re.search(r'\[node name="[^"]+" type="(?:TileMap|TileMapLayer)"', scene_text):
        ERRORS.append(f"TileMap node found in {scene.relative_to(ROOT)}; this project uses image-based blocks")

# Chapter data must provide distinct battle and story background types.
chapter_data = read(ROOT / "scripts/core/chapter_data.gd")
story_dialogue = read(ROOT / "scripts/ui/story_dialogue.gd")
if "BACKGROUND_SCENES" not in chapter_data or "background_scene_for" not in chapter_data:
    ERRORS.append("ChapterData is missing editable chapter background scene entries")
if "ChapterData.background_scene_for(chapter)" not in story_dialogue:
    ERRORS.append("Story Dialogue must load chapter background scenes, not image textures as PackedScenes")

# Settings/keybind persistence and use.
game_state = read(ROOT / "scripts/core/game_state.gd")
settings = read(ROOT / "scripts/ui/settings.gd")
if '"keybinds"' not in game_state or "clean_binds" not in game_state:
    ERRORS.append("GameState does not preserve keybinds when loading saves")
settings_scene = read(ROOT / "scenes/ui/settings.tscn")
if '"pause"' not in game_state or 'name="pause"' not in settings_scene:
    ERRORS.append("Settings are missing the customizable Pause/Resume binding")
if "_is_action_down" not in battle or "_matches_action" not in battle:
    ERRORS.append("Battle controls do not use customized keybinds for both pressed and held movement")
if "NOTIFICATION_APPLICATION_FOCUS_OUT" not in battle or "auto_pause" not in battle:
    ERRORS.append("The Auto-Pause setting is stored but not applied when the app loses focus")

tutorial_scene = read(ROOT / "scenes/ui/tutorial.tscn")
tutorial_script = read(ROOT / "scripts/ui/tutorial.gd")
if 'name="HowToPlayPanel"' not in tutorial_scene or 'name="KeybindSummary"' not in tutorial_scene:
    ERRORS.append("Tutorial is missing the right-side How To Play/keybind panel")
if "GameState.get_keybinds()" not in tutorial_script or "SCORING" not in tutorial_script:
    ERRORS.append("Tutorial does not show the current keybinds and scoring rules")

# Pause menu wiring and result screen parse safety.
pause_script = read(ROOT / "scripts/ui/battle_pause.gd")
if "signal resume_requested" not in pause_script or "signal quit_requested" not in pause_script:
    ERRORS.append("Battle pause overlay custom signals are missing")
if re.search(r"^ +\$Rabbitz\.visible", read(ROOT / "scripts/ui/battle_results.gd"), re.M):
    ERRORS.append("Battle results has unexpected top-level indentation before Rabbitz visibility")
battle_scene = read(ROOT / "scenes/gameplay/battle_arena.tscn")
if 'name="Enemy panel"' not in battle_scene or 'name="EnemyCard" type="Control" parent="Enemy panel"' not in battle_scene:
    ERRORS.append("Battle arena is missing the editable EnemyCard container")
if 'get_node_or_null("PlayerBoardPanel/BoardNameTag/TextureRect/BoardNameLabel")' not in battle:
    ERRORS.append("Player Tetris board name label path does not match the scene tree")
if 'get_node_or_null("BotBoardPanel/BoardNameTag/TextureRect/BoardNameLabel")' not in battle:
    ERRORS.append("Enemy Tetris board name label path does not match the scene tree")
if "_fit_enemy_to_card" not in battle or "enemy_card.add_child(instance)" not in battle:
    ERRORS.append("Chapter enemy is not scaled into and instanced under the enemy card")
if "_tick_feedback(delta)" not in battle or "feedback_label.visible = false" not in battle or "feedback_time_left" not in battle:
    ERRORS.append("Battle skill feedback is missing its auto-hide timer")
if '[node name="FeedbackLabel" type="Label" parent="." unique_id=1309975138]\nvisible = false' not in battle_scene:
    ERRORS.append("Battle skill feedback label must start hidden")
for result_scene, button_names in {
    "scenes/ui/defeat.tscn": ["RetryButton", "VillageButton"],
    "scenes/ui/victory.tscn": ["NextChapterButton", "VillageButton"],
}.items():
    result_text = read(ROOT / result_scene)
    if 'type="TextureButton"' not in result_text:
        ERRORS.append(f"{result_scene} must preserve the project's TextureButton controls")
    for button_name in button_names:
        if f'name="{button_name}" type="TextureButton"' not in result_text:
            ERRORS.append(f"{result_scene} is missing its required {button_name}")
    for texture_property in ["texture_normal", "texture_pressed", "texture_hover"]:
        if texture_property not in result_text:
            ERRORS.append(f"{result_scene} is missing TextureButton state: {texture_property}")

# Confirm all seven pieces, all six inventory items, and the current target curve.
item_catalog = read(ROOT / "scripts/core/item_catalog.gd")
for item_id in ["curse_potion", "smoke_bomb", "ice_trap", "guardian_shield", "focus_potion", "lucky_clover"]:
    if f'"id":"{item_id}"' not in item_catalog:
        ERRORS.append(f"Item catalogue is missing {item_id}")
if "TARGET_STEP := 500" not in chapter_data or "BATTLE_TIME := 180.0" not in chapter_data:
    ERRORS.append("Chapter targets must increase by 500 and battles must last 180 seconds")

# Preserve source archives; validate any ZIPs included in the editable source.
for archive in ROOT.rglob("*.zip"):
    if ".godot" in archive.parts:
        continue
    try:
        with zipfile.ZipFile(archive) as zf:
            bad_member = zf.testzip()
            if bad_member:
                ERRORS.append(f"Corrupt member in source archive {archive.relative_to(ROOT)}: {bad_member}")
    except Exception as exc:
        ERRORS.append(f"Unable to read source archive {archive.relative_to(ROOT)}: {exc}")

print(f"Project root: {ROOT}")
print("Owner write permissions: checked")
print(f"Resource references checked: {CHECKED_REFS}")
print(f"Image assets decoded: {image_count}")
print(f"Godot scenes: {len(list(ROOT.rglob('*.tscn')))}")
print(f"GDScript files: {len(list(ROOT.rglob('*.gd')))}")
print("Godot runtime parser: not available in this environment; run the included headless test in Godot 4.7")
if ERRORS:
    print("FAILURES:")
    for error in ERRORS:
        print(" -", error)
    sys.exit(1)
print("STATIC PREFLIGHT PASS")
