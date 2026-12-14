
extends Control

const CHAPTER_ONE := 1

# Match the Battle Arena Chapter 1 PanelArt dimensions.
const FRAME_POSITION := Vector2(248.0, 139.0)
const FRAME_SIZE := Vector2(335.0, 414.0)

var step := 0
var board := TetrisBoard.new(42)
var view: TetrisBoardView

var keybinds: Dictionary = {}

var hard_drop_used := false
var soft_drop_used := false

var grid_panel_art: TextureRect
var hold_preview: Control
var next_preview: Control

var last_hold_type := "__unset__"
var last_next_type := "__unset__"


func _ready() -> void:
	keybinds = GameState.get_keybinds()

	$BackButton.pressed.connect(_back)
	$Rabbitz.play("idle")

	_configure_tutorial_frame()
	_setup_tutorial_board()
	_setup_preview_boxes()

	_update_keybind_panel()
	_update_step()


# ==================================================
# CHAPTER 1 FRAME CONFIGURATION
# ==================================================

func _configure_tutorial_frame() -> void:
	grid_panel_art = get_node_or_null("GridPanelArt") as TextureRect

	if grid_panel_art == null:
		push_error("Tutorial: GridPanelArt is missing.")
		return

	# Use the original Chapter 1 frame artwork.
	var frame_path := ChapterData.grid_panel_for(CHAPTER_ONE)

	if ResourceLoader.exists(frame_path):
		var frame_texture := load(frame_path) as Texture2D

		if frame_texture != null:
			grid_panel_art.texture = frame_texture
		else:
			push_error("Tutorial: Could not load Chapter 1 frame texture.")
	else:
		push_error("Tutorial: Missing frame resource: " + frame_path)

	# Standardized frame transform.
	grid_panel_art.position = FRAME_POSITION
	grid_panel_art.size = FRAME_SIZE
	grid_panel_art.custom_minimum_size = FRAME_SIZE

	# Match Battle Arena TextureRect settings.
	grid_panel_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grid_panel_art.stretch_mode = TextureRect.STRETCH_SCALE
	grid_panel_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	grid_panel_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid_panel_art.z_index = 0


# ==================================================
# TETRIS BOARD
# ==================================================

func _setup_tutorial_board() -> void:
	if grid_panel_art == null:
		return

	var layout: Dictionary = ChapterData.layout_for(CHAPTER_ONE)
	var grid_rect: Rect2 = layout["grid"]

	# Calculate the actual playable grid boundaries.
	var inner_pos := Vector2(
		FRAME_SIZE.x * grid_rect.position.x,
		FRAME_SIZE.y * grid_rect.position.y
	)

	var inner_size := Vector2(
		FRAME_SIZE.x * grid_rect.size.x,
		FRAME_SIZE.y * grid_rect.size.y
	)

	# Exactly 10 columns and 20 rows.
	var cell_dimensions := Vector2(
		inner_size.x / float(TetrisBoard.WIDTH),
		inner_size.y / float(TetrisBoard.HEIGHT)
	)

	# Create the board renderer.
	view = TetrisBoardView.new()
	view.name = "TutorialBoard"

	# Position the board inside the original frame.
	view.position = (grid_panel_art.position + inner_pos).round()

	# Match Chapter 1 cell dimensions.
	view.cell_dimensions = cell_dimensions

	view.show_ghost = true
	view.z_index = 2
	view.clip_contents = true

	add_child(view)
	view.set_model(board)


# ==================================================
# HOLD AND NEXT PREVIEW BOXES
# ==================================================

func _setup_preview_boxes() -> void:
	if grid_panel_art == null:
		return

	var layout: Dictionary = ChapterData.layout_for(CHAPTER_ONE)

	var hold_rect: Rect2 = layout["hold"]
	var next_rect: Rect2 = layout["next"]

	# HOLD
	hold_preview = Control.new()
	hold_preview.name = "TutorialHoldPreview"

	hold_preview.position = grid_panel_art.position + Vector2(
		FRAME_SIZE.x * hold_rect.position.x,
		FRAME_SIZE.y * hold_rect.position.y
	)

	hold_preview.size = Vector2(
		FRAME_SIZE.x * hold_rect.size.x,
		FRAME_SIZE.y * hold_rect.size.y
	)

	hold_preview.clip_contents = true
	hold_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_preview.z_index = 3

	add_child(hold_preview)

	# NEXT
	next_preview = Control.new()
	next_preview.name = "TutorialNextPreview"

	next_preview.position = grid_panel_art.position + Vector2(
		FRAME_SIZE.x * next_rect.position.x,
		FRAME_SIZE.y * next_rect.position.y
	)

	next_preview.size = Vector2(
		FRAME_SIZE.x * next_rect.size.x,
		FRAME_SIZE.y * next_rect.size.y
	)

	next_preview.clip_contents = true
	next_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	next_preview.z_index = 3

	add_child(next_preview)

	_refresh_preview_boxes()


# ==================================================
# GAME PROCESS
# ==================================================

func _process(delta: float) -> void:
	if step < 5:

		# Same normal gravity as Battle Arena.
		var result: Dictionary = board.tick(delta, 1.0)

		if bool(result.get("overflow", false)):
			board.reset()

			last_hold_type = "__unset__"
			last_next_type = "__unset__"

		_check_step()

	if is_instance_valid(view):
		view.refresh()
		_refresh_preview_boxes()


# ==================================================
# PLAYER INPUT
# ==================================================

func _input(event: InputEvent) -> void:
	if step >= 5 or not (event is InputEventKey):
		return

	var key_event := event as InputEventKey

	if not key_event.pressed or key_event.echo:
		return

	var code := key_event.keycode

	if _matches(code, "move_left", [KEY_A, KEY_LEFT]):
		board.move(-1, 0)

	elif _matches(code, "move_right", [KEY_D, KEY_RIGHT]):
		board.move(1, 0)

	elif _matches(code, "rotate", [KEY_W, KEY_UP, KEY_X]):
		board.rotate_piece()

	elif _matches(code, "soft_drop", [KEY_S, KEY_DOWN]):
		var moved_down := board.soft_drop()

		if step == 2 and moved_down:
			soft_drop_used = true

	elif _matches(code, "hard_drop", [KEY_SPACE]):
		var result: Dictionary = board.hard_drop()

		hard_drop_used = true

		if bool(result.get("overflow", false)):
			board.reset()

	elif _matches(code, "hold", [KEY_C]):
		board.hold_piece()

	else:
		return

	_check_step()

	if is_instance_valid(view):
		view.refresh()

	_refresh_preview_boxes()

	get_viewport().set_input_as_handled()


func _matches(code: int, action: String, defaults: Array) -> bool:
	if keybinds.has(action) and code == int(keybinds[action]):
		return true

	var primary := int(defaults[0]) if not defaults.is_empty() else -1

	for fallback in defaults:
		if int(fallback) != primary and code == int(fallback):
			return true

	return not keybinds.has(action) and defaults.has(code)


# ==================================================
# TUTORIAL PROGRESSION
# ==================================================

func _check_step() -> void:
	var previous := step

	match step:
		0:
			if board.origin.x != 3:
				step = 1

		1:
			if board.rotation != 0:
				step = 2

		2:
			if soft_drop_used:
				step = 3

		3:
			if board.held_type != "":
				step = 4

		4:
			if hard_drop_used:
				step = 5

	if step != previous:

		if step == 2:
			soft_drop_used = false

		if step == 4:
			hard_drop_used = false

		_update_step()


func _update_step() -> void:
	var prompts := [
		"MOVE: Use your Move Left / Move Right keys to position the falling gem piece on the grid.",

		"ROTATE: Turn the falling piece to fit the empty spaces in the board.",

		"SOFT DROP: Move the piece downward faster to place it carefully.",

		"HOLD: Store your current piece in the HOLD box and switch to the next piece.",

		"HARD DROP: Drop the piece instantly to lock it into the Tetris grid.",

		"TRAINING COMPLETE! Clear lines to score points. Reach the chapter target within 03:00 to win the Battle Arena."
	]

	$Instructions.text = "[center]" + prompts[clampi(step, 0, prompts.size() - 1)] + "[/center]"


# ==================================================
# KEYBIND PANEL
# ==================================================

func _update_keybind_panel() -> void:
	var names := {
		"move_left": "MOVE LEFT",
		"move_right": "MOVE RIGHT",
		"rotate": "ROTATE",
		"soft_drop": "SOFT DROP",
		"hard_drop": "HARD DROP",
		"hold": "HOLD",
		"skill_1": "USE SKILL SLOT 1",
		"skill_2": "USE SKILL SLOT 2",
		"skill_3": "USE SKILL SLOT 3",
		"pause": "PAUSE / RESUME"
	}

	var lines := PackedStringArray([
		"[center][b]BATTLE ARENA KEYS[/b][/center]"
	])

	for action in names:
		var key_name := OS.get_keycode_string(
			int(keybinds.get(
				action,
				GameState.KEY_DEFAULTS.get(action, 0)
			))
		)

		lines.append(
			"[color=#f6d99b]%s[/color]  [right][b]%s[/b][/right]"
			% [names[action], key_name]
		)

	lines.append("")
	lines.append("[b]SCORING[/b]")
	lines.append("Single 80  •  Double 160")
	lines.append("Triple 200 • Tetris 400")

	lines.append("")
	lines.append("[b]BATTLE RULES[/b]")
	lines.append(
		"3 minutes per battle. Reach the chapter target first, or have the higher score when the timer ends."
	)

	lines.append("")
	lines.append("[b]SKILLS[/b]")
	lines.append(
		"Equip up to three shop skills. Press the matching Skill Slot key or click its icon during battle."
	)

	lines.append(
		"Skill Slot 1, 2 and 3 keys can be changed in Settings > Keybinds."
	)

	$HowToPlayPanel/KeybindSummary.text = "[left]" + "\n".join(lines) + "[/left]"


# ==================================================
# HOLD AND NEXT PREVIEW RENDERING
# ==================================================

func _refresh_preview_boxes() -> void:

	if hold_preview != null and last_hold_type != board.held_type:
		last_hold_type = board.held_type
		_render_preview(hold_preview, last_hold_type)

	if next_preview != null:
		var next_info: Dictionary = board.get_next_info()
		var next_type := str(next_info.get("type", ""))

		if last_next_type != next_type:
			last_next_type = next_type
			_render_preview(next_preview, last_next_type)


func _render_preview(container: Control, piece_type: String) -> void:
	TetrisBoardView.render_piece_preview(
		container,
		piece_type,
		16.0
	)


# ==================================================
# BACK TO MENU
# ==================================================

func _back() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)
