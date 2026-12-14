# PIXELRABBIT — Grid, Nameplates and Story Dialogue Update

## Tetris cell sizing

- The logical board remains 10 columns by 20 rows for Tutorial and all five Battle Arena chapters.
- Each rendered gem texture now occupies the full `cell_size × cell_size` rectangle; the former one-pixel gutter has been removed.
- HOLD and NEXT previews reuse the same per-piece gem texture and scale square cells to fit within each preview container.
- Board movement, rotation, collision, hard drop, locking and line clear continue to use integer `Vector2i` grid coordinates in `TetrisBoard`.
- Board origin and cell pitch are rounded to whole viewport pixels for stable pixel-art rendering.

## Player and enemy nameplates

- The Battle Arena scene has editable `BoardNameTag/BoardNameLabel` nodes under both board panels.
- The player plate displays the saved profile nickname, falling back to `RABBITZ`.
- The enemy plate displays the current chapter enemy from `ChapterData`.
- The five title-plate rectangles and colors are selected from chapter layout data so the label sits on the corresponding chapter panel's upper blank plaque.

## Chapter story conversations

- Each chapter now has a short multi-page scene conversation before the battle.
- Dialogue portraits use scene-authored AnimatedSprite2D character nodes for Mantiquest, Rabbitz and Pigchant. The chapter enemy remains visible for its own lines.
- `NEXT` advances the conversation; `BEGIN BATTLE` becomes visible only on the final page.
- Story setup follows the five-land Heartlight arc: forest corruption, cave crystal, village lantern key, frozen shrine seal, and the Dark Keep confrontation.

## Ending conversation

- The existing ending scene now presents a post-VILLIAN dialogue sequence with VILLIAN, Mantiquest, Rabbitz and Pigchant.
- The final narration shows the heroes together, then reveals the existing Credits and Village buttons.

## Validation limitation

This workspace does not have the Godot executable available, so the project has been checked statically only. Import/parse and live input testing must still be run in Godot 4.7. The included `tests/logic_smoke_test.gd` adds checks for edge-to-edge preview cells, full-cell board rendering, chapter grid panels and target progression.
