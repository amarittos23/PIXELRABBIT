# PIXELRABBIT Battle Arena / Results Fix

This patch is based on the latest `PixelRabbit_Finished.zip` supplied in the conversation.

## Battle board alignment

- Retained the 10 x 20 integer-cell Tetris model and the seven original single-gem block textures.
- Uses separate measured X/Y cell dimensions so the board renderer maps logical cells exactly onto the grid openings in the five supplied chapter-panel images.
- Rounds each cell edge independently; adjacent cells share the same rounded edge and do not leave one-pixel gutters.
- Updated per-chapter grid measurements for Hollow Cave, Forgotten Village, Frostfall Shrine, and Dark Keep.
- Measured HOLD/NEXT preview rectangles against the dark inner box area rather than the outer plaque/label area.
- Preview pieces use the same single-cell gem textures, remain square, are centered, and are clipped to the preview boxes.

## Enemy card and feedback

- The chapter enemy AnimatedSprite2D is placed under `Enemy panel/EnemyCard`.
- Enemy scaling is calculated from the actual first frame texture and the enemy card's available size, preserving the sprite scene's authored base scale.
- The skill feedback label starts hidden and automatically clears/hides after its short display interval.

## Result screens

- Battle outcomes now route to `scenes/ui/victory.tscn` or `scenes/ui/defeat.tscn`.
- Defeat has only Retry and Back to Village actions.
- Victory has only Next Chapter and Back to Village actions.
- Both use the existing wood panel, project theme, and TextureButton normal/hover/pressed assets.
- Chapter 5 victory continues to the existing ending scene after the boss death animation.
- `battle_results.gd` is retained as a compatibility redirect so an older link to BattleResults does not open the previous combined results screen.

## Scene-name label fix

The board name labels are children of `BoardNameTag/TextureRect`, so their script paths now match the scene hierarchy. The button texture is resized to the title/nameplate area and the label is centered over it.

## Validation

`python tests/preflight.py` passes. It checks project resource paths, image readability, chapter layouts, result-scene TextureButtons, enemy card wiring, and skill-feedback auto-hide wiring. Godot 4.7 is not installed in this environment, so its script parser and live scene rendering could not be run here. Open the project in Godot 4.7 and run `tests/logic_smoke_test.gd` in headless mode for runtime validation.
