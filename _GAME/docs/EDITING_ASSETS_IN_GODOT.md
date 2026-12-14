# Editing PIXELRABBIT Artwork and Animation in Godot

The major game artwork is imported as editable image resources and shown as TextureRect, TextureButton, Sprite2D or AnimatedSprite2D nodes. This guide identifies the main editable entry points. Some secondary UI labels, cards and buttons are still assembled by `ui_helpers.gd` at runtime; their image assets remain editable, but their layout is not yet fully scene-authored.

## 1. Main menu and official logo

Open `scenes/ui/main_menu.tscn`. In the Scene dock select:

- `BackgroundArtwork` — the valley background image.
- `PixelRabbitLogo` — the owner-supplied transparent PIXELRABBIT logo.
- `Rabbitz` and `Pigchant` — original character scene instances.
- `NewGameButton`, `ContinueButton`, `TutorialButton`, `SettingsButton`, `CreditsButton`, `ExitButton` — image TextureButtons.

Use the Inspector to change position, size, texture and filtering. Source button images are in `assets/ui/`.

## 2. Pigchant's shop interior

Open `scenes/ui/shop.tscn`. The tiled wall/floor and individual furniture/stock nodes are directly editable:

- `BackgroundArtwork`, `WoodFloor`
- `BackShelfLeft`, `BackShelfMiddle`, `BackFridge`
- `LeftDisplayCase`, `CenterAisleDisplay`, `FrontCounter`, `CounterRegister`
- crates, bottles, produce and Pigchant's character instance

The original k0mbuch.art atlas is retained under `assets/third_party/almacen_interior_k0mbuch/tileset.png`; derived individual PNGs are under `assets/environment/shop/`.

## 3. Chapter environments

Open any scene in `scenes/backgrounds/`. Each chapter background contains separate image layers. Select a TextureRect to move, resize, replace or reorder a part of the environment. Chapters 3 and 5 currently use layered compositions over existing base art; see `MISSING_ASSETS.md` for the remaining visual gap.

## 4. Original character animations

Open a character scene under `scenes/characters/`, select its AnimatedSprite2D node, then open the SpriteFrames resource from the Inspector. You can:

- Add/remove frames.
- Drag frames to change their order.
- Change animation speed (FPS).
- Set looping or one-shot behavior.
- Create a new animation from available extracted frames.

The editable SpriteFrames resources are in `assets/characters/sprite_frames/`. Extracted PNG frames are in `assets/characters/frames/<character>/<animation>/`. Untouched source sheets and original source ZIPs are in `assets/characters/source/`.

Open `scenes/previews/character_animation_gallery.tscn` and press F6 to preview all four original characters. Press 1–4 to select Rabbitz, Pigchant, Mantiquest or Villian; Left/Right changes that character's animation.

## 5. Enemy images and item/block gallery

- `scenes/enemies/*.tscn` contains editable Sprite2D artwork and an AnimationPlayer `idle` bob track; the corresponding source PNGs are under `assets/enemies/`. Open the AnimationPlayer to adjust the non-destructive movement effect.
- Open `scenes/previews/enemy_art_gallery.tscn` to inspect all four chapter opponent images.
- Open `scenes/previews/asset_library_gallery.tscn` and press F6 to view the seven tetromino textures and six item PNGs as editable TextureRect nodes.
- Individual blocks: `assets/blocks/block_*.png`.
- Item icons: `assets/ui/items/`.
- Full source atlases remain in `assets/blocks/`, `assets/ui/items/` and `assets/third_party/`.

The four chapter enemies now use frame-by-frame SpriteFrames extracted from the user's supplied sprite sheets. Open `scenes/enemies/moss_slime.tscn`, `cave_wraith.tscn`, `ruin_goblin.tscn` or `ice_elemental.tscn`, then edit the corresponding `.tres` resource and individual PNGs in `assets/enemies/chapter*_frames/`.

### Edit the Chapter Enemy and Lucky Clover animations

- Chapter 1 Moss Slime: `assets/enemies/moss_slime_frames.tres`.
- Chapter 2 Cave Wraith: `assets/enemies/cave_wraith_frames.tres`.
- Chapter 3 Ruin Goblin: `assets/enemies/ruin_goblin_frames.tres`.
- Chapter 4 Ice Golem: `assets/enemies/ice_golem_frames.tres`.
- The individual frames and original atlases are preserved in `assets/enemies/chapter*_frames/` and `assets/enemies/source_sheets/`.
- Lucky Clover: open `scenes/ui/shop.tscn`, select `Card6/Icon`, and edit `assets/ui/items/clover_sprite_frames.tres`. Its 64 original 32×32 frames are under `assets/ui/items/clover_frames/`.

## 6. Pause, rewards and other screens

Open `scenes/ui/battle_pause.tscn` and `scenes/ui/rewards.tscn` to edit their panel, buttons and text nodes directly. The visible screen layouts are authored as scene nodes. GDScript connects their signals and updates dynamic text/state. The battle-board cells are intentionally positioned at runtime from imported block textures because they are dynamic gameplay objects.

## 7. Font and audio

- Project Theme: `assets/themes/pixelrabbit_theme.tres`.
- Font: `assets/fonts/Hollowbit.ttf` (follow its included license; do not redistribute as a standalone font pack).
- Audio manager: `scripts/core/audio_manager.gd`.
- Looping background music: `assets/audio/bgm/the_arplands.ogg` (LordZintick, CC0).
- SFX and victory/defeat cues: `assets/audio/sfx/` and `assets/audio/music_cues/`.

The Music setting controls the looping track and result cues; SFX controls one-shot effects.

## 8. Keep pixel art crisp

Keep texture filtering on Nearest, preserve source proportions and use integer-friendly scaling where possible. Do not flatten transparent sprite sheets or crop original source files in place; save derived crops as new files and keep the original atlas.

## Ensure files are not Read-only (Windows)

The distributed ZIP is created without the ZIP Read-only attribute and with owner-write permissions for all files. After extracting it, the project can be edited normally. If Windows or a third-party extractor applies Read-only flags anyway, run `MAKE_PROJECT_EDITABLE.bat` beside the `PixelRabbit` folder, or run `MAKE_PROJECT_EDITABLE.ps1` from PowerShell.

To verify on any OS, open a terminal in the `PixelRabbit` folder and run:

```bash
python tests/check_writable.py
```

To repair owner write permission on Unix-like systems:

```bash
python tests/check_writable.py --fix
```

Edit the source assets under `assets/`, the `.tscn` files under `scenes/`, the `.tres` SpriteFrames resources, and the `.gd` scripts. Godot's generated `.godot/` import/cache files are managed by the engine and should not be edited directly; they are regenerated from the editable source files.
