# Latest Tetris / Tutorial / Pause Patch

Applied to the latest `PixelRabbit_UI_Alignment_Fixed.zip` upload.

## Changes

- Tutorial board now uses the same normal gravity multiplier (`1.0`) as the battle board. The previous `0.10` multiplier made each row take about ten times longer to fall.
- Tutorial soft-drop training step now advances only after the player presses the configured soft-drop key and the piece moves down.
- Added one shared preview renderer in `scripts/gameplay/board_view.gd`. It computes gem size from the actual HOLD/NEXT control bounds, centers the shape, clips overflow and uses the same single-square block textures as the active board.
- Battle Arena now caches the piece displayed in each preview container and only redraws a preview when its piece type changes, avoiding per-frame node creation.
- Battle pause UI is now authored directly as ordinary nodes in `scenes/gameplay/battle_arena.tscn`: `BattlePause`, `Dimmer`, `PausePanel`, `PauseTitle`, `ResumeButton`, `QuitButton`, and button labels. Its script only connects the scene's existing buttons and emits signals. The standalone `scenes/ui/battle_pause.tscn` is retained, not deleted.
- Extended the logic smoke test to check that a ghost landing reaches the bottom row, hard drop locks into the bottom row, and a four-cell preview fits inside a narrow preview box.

## Testing limitation

The archive was checked and the project preflight/resource-reference checks are run during packaging. Godot 4.7 is not installed in this workspace, so editor parsing and live gameplay could not be executed here. Run `tests/logic_smoke_test.gd` from Godot 4.7 after importing the project.
