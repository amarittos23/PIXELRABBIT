# PIXELRABBIT UI Alignment Patch

This pass addresses the alignment issues visible in the latest Chapter 1 battle, tutorial, and settings screenshots.

## Battle Arena
- All five chapter board columns now keep the same 335 x 530 parent bounds.
- Chapter panel artwork is aspect-fitted inside the shared column rather than stretched or changing the score row height.
- Score boxes keep one shared baseline for Chapters 1-5.
- The feedback message has been moved above the playing boards so it no longer covers the score labels.
- Per-chapter grid, HOLD, and NEXT fractions were recalibrated against the supplied grid panel images.
- HOLD/NEXT previews are aligned to the painted side boxes while remaining square gem sprites.

## Tutorial
- Replaced the plain wood practice board with the actual Chapter 1 Tetris grid-panel artwork.
- Tutorial board is interactive and uses the same `TetrisBoardView` renderer and square gem sprites as Battle Arena.
- Added visual HOLD and NEXT previews in the artwork's side boxes.
- The right-side panel retains live keybind labels, scoring, battle rules, and skill instructions.

## Settings
- Rebind actions now use the supplied textured button assets.
- Key labels and current key values are separated and consistently aligned.
- Reset and Save & Back controls use the same button texture family.
- Custom keybind changes are still saved through `GameState`.

## Pause Menu
- Pause overlay now uses the supplied wood panel and textured Resume / Quit buttons.
- Panel is centered at the 1280 x 720 design resolution with a dimmed background.

## Validation note
- Resource and scene path checks can be performed statically, but this workspace does not include the Godot executable. The project still needs to be opened in the user's Godot 4.7 editor for runtime verification at their chosen window size.
