extends Control

## Battle Arena Controller
## Two-board Tetris score-race battle across Chapters 1-5.
## - Tetris boards strictly inside chapter-specific grid panel art.
## - Fixed shape-to-gem colors matching the owner reference image.
## - Working HOLD & NEXT preview puzzle boxes.
## - Equipped shop skills with icons, counts, hotkeys and cooldowns.
## - Enemy bot difficulty scaling with mistakes & skills.
## - Idle animations loop; character attacks on line clears.
## - 3-minute timer, 80/160/200/400 scoring, target +500 per chapter.

const ItemCatalog = preload("res://scripts/core/item_catalog.gd")
const BattleGridFrameScript = preload("res://scripts/gameplay/battle_grid_frame.gd")

# The exact Chapter 1 PanelArt Transform Inspector reference.
const STANDARD_PANEL_ART_POSITION := Vector2(0.0, 63.0)
const STANDARD_PANEL_ART_SIZE := Vector2(335.0, 414.0)

var chapter := 1
var target_score := 1500
var remaining_time := 180.0
var player_score := 0
var bot_score := 0

var player_board := TetrisBoard.new(73)
var bot_board := TetrisBoard.new(199)
var player_view: TetrisBoardView
var bot_view: TetrisBoardView

var bot_cfg: Dictionary = {}
var bot_clock := 0.0
var bot_item_clock := 0.0

var player_sprite: AnimatedSprite2D
var enemy_sprite: AnimatedSprite2D

var pause_overlay: BattlePauseOverlay
var paused := false
var battle_active := true
var resolving_attack := false

# Input repeat handling
var horizontal_hold_direction := 0
var horizontal_repeat_clock := 0.0
var soft_drop_repeat_clock := 0.0

# Skills / items
var player_items: Dictionary = {}
var player_cooldowns: Dictionary = {}
var bot_items: Dictionary = {
	"curse_potion": 1,
	"smoke_bomb": 1,
	"ice_trap": 1,
	"guardian_shield": 1,
	"focus_potion": 1,
	"lucky_clover": 1
}
var bot_cooldowns: Dictionary = {}
var effects := {
	"player": {"curse": 0, "smoke": 0.0, "ice": 0.0, "shield": 0, "focus": 0.0, "clover": 0.0},
	"bot": {"curse": 0, "smoke": 0.0, "ice": 0.0, "shield": 0, "focus": 0.0, "clover": 0.0}
}

var attack_queue: Array[String] = []
var attack_running := false

# UI Nodes
@onready var bg_rect := get_node_or_null("BackgroundArtwork") as TextureRect
@onready var title_label := get_node_or_null("HeaderPanel/TitleLabel") as Label
@onready var target_label := get_node_or_null("HeaderPanel/TargetLabel") as Label
@onready var timer_label := get_node_or_null("HeaderPanel/TimerLabel") as Label
@onready var player_score_label := get_node_or_null("PlayerBoardPanel/PlayerScoreBox/ScoreLabel") as Label
@onready var bot_score_label := get_node_or_null("BotBoardPanel/BotScoreBox/ScoreLabel") as Label
@onready var feedback_label := get_node_or_null("FeedbackLabel") as Label
@onready var player_panel_art := get_node_or_null("PlayerBoardPanel/PanelArt") as TextureRect
@onready var bot_panel_art := get_node_or_null("BotBoardPanel/PanelArt") as TextureRect
@onready var player_board_name_tag := get_node_or_null("PlayerBoardPanel/BoardNameTag") as Panel
@onready var player_board_name_bg := get_node_or_null("PlayerBoardPanel/BoardNameTag/TextureRect") as TextureRect
@onready var player_board_name_label := get_node_or_null("PlayerBoardPanel/BoardNameTag/TextureRect/BoardNameLabel") as Label
@onready var bot_board_name_tag := get_node_or_null("BotBoardPanel/BoardNameTag") as Panel
@onready var bot_board_name_bg := get_node_or_null("BotBoardPanel/BoardNameTag/TextureRect") as TextureRect
@onready var bot_board_name_label := get_node_or_null("BotBoardPanel/BoardNameTag/TextureRect/BoardNameLabel") as Label
@onready var player_hold_container := get_node_or_null("PlayerBoardPanel/HoldContainer") as Control
@onready var player_next_container := get_node_or_null("PlayerBoardPanel/NextContainer") as Control
@onready var bot_hold_container := get_node_or_null("BotBoardPanel/HoldContainer") as Control
@onready var bot_next_container := get_node_or_null("BotBoardPanel/NextContainer") as Control
@onready var enemy_name_label := _find_enemy_name_label()

var player_skill_slots: Array[Dictionary] = []
var bot_skill_slots: Array[Dictionary] = []
var _preview_piece_cache: Dictionary = {}


func _find_enemy_name_label() -> Label:
	for path in ["CardBg/EnemyNameLabel", "Enemy panel/CardBg/EnemyNameLabel", "EnemyPanel/CardBg/EnemyNameLabel"]:
		var label_node := get_node_or_null(path) as Label
		if label_node != null:
			return label_node
	return null


func _find_enemy_container() -> Control:
	for path in ["Enemy panel/EnemyCard", "EnemyPanel/EnemyCard", "EnemyCard"]:
		var card := get_node_or_null(path) as Control
		if card != null:
			return card
	return null


func _set_label_text(lbl: Label, value: String, node_path: String = "") -> void:
	if lbl != null:
		lbl.text = value
	elif node_path != "":
		push_warning("BattleArena: Missing Label at '%s'" % node_path)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		var settings: Dictionary = GameState.data.get("settings", {})
		if bool(settings.get("auto_pause", true)) and battle_active and not paused and pause_overlay != null:
			_toggle_pause()


func _ready() -> void:
	chapter = clampi(int(GameState.data.get("current_chapter", 1)), 1, 5)
	target_score = ChapterData.target_for(chapter)
	remaining_time = ChapterData.BATTLE_TIME
	bot_cfg = ChapterData.bot_for(chapter)

	_setup_environment()
	_setup_boards()
	_setup_characters()
	_setup_skill_panels()
	_load_player_items()
	if feedback_label != null:
		feedback_label.text = ""
		feedback_label.visible = false

	var pause_btn := get_node_or_null("PauseButton") as BaseButton
	if pause_btn != null:
		pause_btn.pressed.connect(_toggle_pause)
	pause_overlay = get_node_or_null("BattlePause") as BattlePauseOverlay
	if pause_overlay != null:
		pause_overlay.visible = false
		pause_overlay.resume_requested.connect(_toggle_pause)
		pause_overlay.quit_requested.connect(_quit_battle)
		if pause_overlay.has_signal("settings_requested") and not pause_overlay.settings_requested.is_connected(_on_pause_settings_requested):
			pause_overlay.settings_requested.connect(_on_pause_settings_requested)
		pause_overlay.z_index = 100

	_refresh()


func _setup_environment() -> void:
	# Each chapter keeps its own full-screen environment background.
	var bg_tex := load(ChapterData.background_for(chapter)) as Texture2D
	if bg_tex != null and bg_rect != null:
		bg_rect.texture = bg_tex

	# PanelArt is an old image-based frame. Hide it because the editable
	# BattleGridFrame is now drawn entirely by GDScript.
	if player_panel_art != null:
		player_panel_art.visible = false
	if bot_panel_art != null:
		bot_panel_art.visible = false

	var player_display_name := str(GameState.data.get("nickname", "")).strip_edges()
	if player_display_name.is_empty():
		player_display_name = "RABBITZ"
	var board_player_name := player_display_name.to_upper()
	if board_player_name.length() > 12:
		board_player_name = board_player_name.substr(0, 11) + "."
	var enemy_display_name := ChapterData.enemy_for(chapter)
	var player_card_name := get_node_or_null("PlayerCard/PlayerNameLabel") as Label
	_set_label_text(player_card_name, player_display_name.to_upper(), "PlayerCard/PlayerNameLabel")
	_set_label_text(title_label, "PIXELRABBIT  •  %s" % ChapterData.name_for(chapter).to_upper(), "HeaderPanel/TitleLabel")
	_set_label_text(target_label, "TARGET SCORE: [%s]" % _format_number(target_score), "HeaderPanel/TargetLabel")
	_set_label_text(enemy_name_label, enemy_display_name.to_upper(), "EnemyCard/EnemyNameLabel")
	_set_label_text(player_board_name_label, board_player_name, "PlayerBoardPanel/BoardNameTag/TextureRect/BoardNameLabel")
	_set_label_text(bot_board_name_label, enemy_display_name.to_upper(), "BotBoardPanel/BoardNameTag/TextureRect/BoardNameLabel")

func _setup_boards() -> void:
	var player_panel := get_node_or_null("PlayerBoardPanel") as Control
	var bot_panel := get_node_or_null("BotBoardPanel") as Control
	if player_panel == null or bot_panel == null:
		push_error("Battle Arena: PlayerBoardPanel or BotBoardPanel is missing.")
		return

	# One shared Chapter 1 reference layout is used for every chapter. The new
	# frame itself is code-drawn, so the inner playfield and all preview boxes
	# always have identical geometry while their visual theme changes by chapter.
	var layout: Dictionary = ChapterData.layout_for(1)
	_ensure_code_frame(player_panel, "PlayerCodeGridFrame")
	_ensure_code_frame(bot_panel, "BotCodeGridFrame")

	var art_origin := STANDARD_PANEL_ART_POSITION
	var art_size := STANDARD_PANEL_ART_SIZE

	# The board-name plaques use the same Chapter 1 position and dimensions.
	var title_rect: Rect2 = layout["title"]
	var title_position := art_origin + Vector2(
		art_size.x * title_rect.position.x,
		art_size.y * title_rect.position.y
	)
	var title_size := Vector2(
		art_size.x * title_rect.size.x,
		art_size.y * title_rect.size.y
	)
	if player_board_name_tag != null and player_board_name_label != null:
		_configure_board_name_tag(player_board_name_tag, player_board_name_bg, player_board_name_label, title_position, title_size)
	if bot_board_name_tag != null and bot_board_name_label != null:
		_configure_board_name_tag(bot_board_name_tag, bot_board_name_bg, bot_board_name_label, title_position, title_size)

	# Exact Chapter 1 inner playfield bounds. The 20th row ends exactly at the
	# bottom rail; do not add an extra cell or an extra row of empty space.
	var grid_rect: Rect2 = layout["grid"]
	var inner_pos := Vector2(
		art_size.x * grid_rect.position.x,
		art_size.y * grid_rect.position.y
	)
	var inner_size := Vector2(
		art_size.x * grid_rect.size.x,
		art_size.y * grid_rect.size.y
	)
	var cell_dimensions := Vector2(
		inner_size.x / float(TetrisBoard.WIDTH),
		inner_size.y / float(TetrisBoard.HEIGHT)
	)
	var board_position := (art_origin + inner_pos).round()

	if player_view == null or not is_instance_valid(player_view):
		player_view = TetrisBoardView.new()
		player_view.name = "PlayerTetrisBoard"
		player_panel.add_child(player_view)
	player_view.position = board_position
	player_view.cell_dimensions = cell_dimensions
	player_view.z_index = 1
	player_view.clip_contents = true
	player_view.set_model(player_board)

	if bot_view == null or not is_instance_valid(bot_view):
		bot_view = TetrisBoardView.new()
		bot_view.name = "BotTetrisBoard"
		bot_panel.add_child(bot_view)
	bot_view.position = board_position
	bot_view.cell_dimensions = cell_dimensions
	bot_view.z_index = 1
	bot_view.clip_contents = true
	bot_view.set_model(bot_board)

	# HOLD and NEXT containers use the exact same coordinates on both boards.
	var hold_rect: Rect2 = layout["hold"]
	var next_rect: Rect2 = layout["next"]
	if player_hold_container != null:
		player_hold_container.position = art_origin + Vector2(
			art_size.x * hold_rect.position.x,
			art_size.y * hold_rect.position.y
		)
		player_hold_container.size = Vector2(
			art_size.x * hold_rect.size.x,
			art_size.y * hold_rect.size.y
		)
		player_hold_container.clip_contents = true
		player_hold_container.z_index = 2
	if player_next_container != null:
		player_next_container.position = art_origin + Vector2(
			art_size.x * next_rect.position.x,
			art_size.y * next_rect.position.y
		)
		player_next_container.size = Vector2(
			art_size.x * next_rect.size.x,
			art_size.y * next_rect.size.y
		)
		player_next_container.clip_contents = true
		player_next_container.z_index = 2
	if bot_hold_container != null and player_hold_container != null:
		bot_hold_container.position = player_hold_container.position
		bot_hold_container.size = player_hold_container.size
		bot_hold_container.clip_contents = true
		bot_hold_container.z_index = 2
	if bot_next_container != null and player_next_container != null:
		bot_next_container.position = player_next_container.position
		bot_next_container.size = player_next_container.size
		bot_next_container.clip_contents = true
		bot_next_container.z_index = 2


func _ensure_code_frame(panel: Control, frame_name: String) -> Control:
	var frame := panel.get_node_or_null(frame_name) as Control
	if frame == null:
		frame = BattleGridFrameScript.new() as Control
		frame.name = frame_name
		panel.add_child(frame)
		panel.move_child(frame, 0)
	frame.position = STANDARD_PANEL_ART_POSITION
	frame.size = STANDARD_PANEL_ART_SIZE
	frame.custom_minimum_size = STANDARD_PANEL_ART_SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.clip_contents = true
	frame.z_index = 0
	frame.call("configure_for_chapter", chapter)
	return frame

func _configure_board_name_tag(tag: Panel, background: TextureRect, label: Label, tag_position: Vector2, tag_size: Vector2) -> void:
	tag.position = tag_position.round()
	tag.size = tag_size.floor()
	tag.visible = true
	tag.clip_contents = true
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if background != null:
		# The plaque background is now styled by this script, not by a frame image.
		background.visible = false
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.z_index = 2
	label.position = Vector2.ZERO
	label.size = tag.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var background_colors := [
		Color(0.30, 0.15, 0.075, 0.98),
		Color(0.18, 0.22, 0.30, 0.98),
		Color(0.20, 0.20, 0.23, 0.98),
		Color(0.36, 0.48, 0.59, 0.98),
		Color(0.30, 0.15, 0.08, 0.98)
	]
	var border_colors := [
		Color(0.86, 0.56, 0.24, 1.0),
		Color(0.58, 0.72, 0.91, 1.0),
		Color(0.96, 0.40, 0.18, 1.0),
		Color(0.82, 0.94, 1.0, 1.0),
		Color(0.82, 0.50, 0.25, 1.0)
	]
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = background_colors[chapter - 1]
	panel_style.border_color = border_colors[chapter - 1]
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(2)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	panel_style.shadow_size = 2
	tag.add_theme_stylebox_override("panel", panel_style)

	label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52, 1.0))
	label.add_theme_color_override("font_outline_color", Color(0.10, 0.055, 0.025, 1.0))
	label.add_theme_constant_override("outline_size", 3)
	var font_size := clampi(int(floorf(tag.size.x / maxf(1.0, float(label.text.length())) * 0.72)), 8, 18)
	label.add_theme_font_size_override("font_size", font_size)


func _setup_characters() -> void:
	# Rabbitz is nested under the PlayerCard's CardBg NinePatchRect in the supplied scene.
	player_sprite = get_node_or_null("PlayerCard/CardBg/Rabbitz") as AnimatedSprite2D
	if player_sprite == null:
		# Keep compatibility with alternate scene layouts from older project copies.
		player_sprite = get_node_or_null("PlayerCard/Rabbitz") as AnimatedSprite2D
	if player_sprite == null:
		push_error("Battle Arena: Rabbitz AnimatedSprite2D was not found at PlayerCard/CardBg/Rabbitz.")
	if player_sprite != null and player_sprite.sprite_frames != null and player_sprite.sprite_frames.has_animation("idle"):
		player_sprite.play("idle")

	var enemy_card := _find_enemy_container()
	if enemy_card == null:
		push_error("Battle Arena: Enemy panel/EnemyCard node is missing.")
		return

	var existing_enemy := enemy_card.get_node_or_null("EnemySprite")
	if existing_enemy != null:
		existing_enemy.queue_free()

	var enemy_scene_path: String = ChapterData.ENEMY_SCENES[chapter - 1]
	var enemy_packed := load(enemy_scene_path) as PackedScene
	if enemy_packed == null:
		push_error("Battle Arena: Cannot load enemy scene: %s" % enemy_scene_path)
		return

	var instance := enemy_packed.instantiate() as AnimatedSprite2D
	if instance == null:
		push_error("Battle Arena: Enemy scene root must be AnimatedSprite2D: %s" % enemy_scene_path)
		return

	instance.name = "EnemySprite"
	instance.centered = true
	instance.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	instance.position = Vector2(enemy_card.size.x * 0.5, enemy_card.size.y * 0.54)
	instance.scale = _fit_enemy_to_card(instance, enemy_card.size)
	instance.visible = true
	instance.z_index = 5
	enemy_card.clip_contents = true
	enemy_card.add_child(instance)
	if instance.sprite_frames != null:
		if instance.sprite_frames.has_animation("idle"):
			instance.play("idle")
		elif instance.sprite_frames.get_animation_names().size() > 0:
			instance.play(instance.sprite_frames.get_animation_names()[0])
	enemy_sprite = instance


func _fit_enemy_to_card(sprite: AnimatedSprite2D, card_size: Vector2) -> Vector2:
	# Preserve each enemy scene's authored base scale, then fit its real first
	# idle frame into the EnemyCard. This also handles the Chapter 4 Ice Golem scene,
	# whose authored scale is intentionally much larger than the other enemies.
	var base_scale := sprite.scale
	var frame_size := Vector2(64.0, 64.0)
	if sprite.sprite_frames != null:
		var animation_name := "idle"
		if not sprite.sprite_frames.has_animation(animation_name):
			var animation_names := sprite.sprite_frames.get_animation_names()
			if not animation_names.is_empty():
				animation_name = str(animation_names[0])
		if sprite.sprite_frames.has_animation(animation_name) and sprite.sprite_frames.get_frame_count(animation_name) > 0:
			var frame_texture := sprite.sprite_frames.get_frame_texture(animation_name, 0)
			if frame_texture != null:
				frame_size = Vector2(frame_texture.get_size())

	var rendered_size := Vector2(
		maxf(1.0, frame_size.x * absf(base_scale.x)),
		maxf(1.0, frame_size.y * absf(base_scale.y))
	)
	var target_size := card_size * Vector2(0.82, 0.78)
	var fit_factor := minf(target_size.x / rendered_size.x, target_size.y / rendered_size.y)
	fit_factor = clampf(fit_factor, 0.01, 8.0)
	return base_scale * fit_factor


func _setup_skill_panels() -> void:
	player_skill_slots.clear()
	for i in range(1, 4):
		var slot_node := get_node_or_null("PlayerSkillsPanel/Slot%d" % i) as Control
		if slot_node == null:
			continue
		var icon := slot_node.get_node_or_null("Icon") as TextureRect
		var name_lbl := slot_node.get_node_or_null("NameLabel") as Label
		var count_lbl := slot_node.get_node_or_null("CountLabel") as Label
		var btn := slot_node.get_node_or_null("ClickBtn") as BaseButton
		if btn != null:
			var slot_idx := i - 1
			btn.pressed.connect(func(): _use_player_item(slot_idx))
		player_skill_slots.append({"slot": slot_node, "icon": icon, "name": name_lbl, "count": count_lbl})

	bot_skill_slots.clear()
	for i in range(1, 4):
		var slot_node := get_node_or_null("BotSkillsPanel/Slot%d" % i) as Control
		if slot_node == null:
			continue
		var icon := slot_node.get_node_or_null("Icon") as TextureRect
		var name_lbl := slot_node.get_node_or_null("NameLabel") as Label
		var count_lbl := slot_node.get_node_or_null("CountLabel") as Label
		bot_skill_slots.append({"slot": slot_node, "icon": icon, "name": name_lbl, "count": count_lbl})


func _load_player_items() -> void:
	var inventory: Dictionary = GameState.data.get("inventory", {})
	var loadout: Array = GameState.data.get("loadout", ["", "", ""])
	for item in loadout:
		var id := str(item)
		if id != "" and inventory.has(id):
			player_items[id] = int(inventory[id])
			player_cooldowns[id] = 0.0


func _process(delta: float) -> void:
	if not battle_active or paused or resolving_attack:
		return

	_tick_feedback(delta)
	remaining_time = maxf(0.0, remaining_time - delta)
	_tick_effects(delta)

	if float(effects["player"]["ice"]) <= 0.0:
		_process_held_movement(delta)

	var player_result := {"lines": 0, "overflow": false}
	if float(effects["player"]["ice"]) <= 0.0:
		var grav_mult: float = 1.0 / maxf(0.1, _slow_multiplier("player"))
		player_result = player_board.tick(delta, grav_mult)

	if bool(player_result.get("overflow", false)):
		_finish("defeat", "board_overflow")
		return
	if int(player_result.get("lines", 0)) > 0:
		_on_clear(true, int(player_result["lines"]))
	if resolving_attack or not battle_active:
		return

	# Bot turn tick
	if float(effects["bot"]["ice"]) <= 0.0:
		bot_clock += delta
		var bot_interval: float = float(bot_cfg.get("place_interval", 1.35)) * _slow_multiplier("bot")
		if bot_clock >= bot_interval:
			bot_clock = 0.0
			_run_bot_turn()
			if resolving_attack or not battle_active:
				return

	# Bot skill attempt
	bot_item_clock += delta
	var item_interval: float = float(bot_cfg.get("item_interval", 14.0))
	if bot_item_clock >= item_interval:
		bot_item_clock = 0.0
		_bot_try_item()

	if remaining_time <= 0.0:
		var outcome := PixelScoreRules.timeout_result(player_score, bot_score)
		_finish(outcome, "time_expired")
		return

	if PixelScoreRules.player_reached_target(player_score, target_score):
		_finish("victory", "target_reached")
	elif PixelScoreRules.player_reached_target(bot_score, target_score):
		_finish("defeat", "target_reached")

	if player_view != null:
		player_view.refresh()
	if bot_view != null:
		bot_view.refresh()
	_refresh()


func _input(event: InputEvent) -> void:
	if not battle_active or resolving_attack:
		return
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	var keybinds: Dictionary = GameState.get_keybinds() if GameState.has_method("get_keybinds") else {}
	var code := key_event.keycode
	var pause_pressed := _matches_action(code, "pause", [KEY_ESCAPE], keybinds)

	if paused:
		if pause_pressed:
			_toggle_pause()
		return

	var player_frozen := float(effects["player"]["ice"]) > 0.0
	var using_skill := (
		_matches_action(code, "skill_1", [KEY_1], keybinds)
		or _matches_action(code, "skill_2", [KEY_2], keybinds)
		or _matches_action(code, "skill_3", [KEY_3], keybinds)
	)
	if player_frozen and not using_skill and not pause_pressed:
		return

	if _matches_action(code, "move_left", [KEY_A, KEY_LEFT], keybinds):
		player_board.move(-1, 0)
	elif _matches_action(code, "move_right", [KEY_D, KEY_RIGHT], keybinds):
		player_board.move(1, 0)
	elif _matches_action(code, "rotate", [KEY_W, KEY_UP, KEY_X], keybinds):
		player_board.rotate_piece()
	elif _matches_action(code, "soft_drop", [KEY_S, KEY_DOWN], keybinds):
		player_board.soft_drop()
	elif _matches_action(code, "hard_drop", [KEY_SPACE], keybinds):
		_player_hard_drop()
	elif _matches_action(code, "hold", [KEY_C], keybinds):
		player_board.hold_piece()
	elif _matches_action(code, "skill_1", [KEY_1], keybinds):
		_use_player_item(0)
	elif _matches_action(code, "skill_2", [KEY_2], keybinds):
		_use_player_item(1)
	elif _matches_action(code, "skill_3", [KEY_3], keybinds):
		_use_player_item(2)
	elif pause_pressed:
		_toggle_pause()

	if player_view != null:
		player_view.refresh()


func _matches_action(code: int, action: String, defaults: Array, binds: Dictionary) -> bool:
	if binds.has(action) and code == int(binds[action]):
		return true
	var first_default := int(defaults[0]) if not defaults.is_empty() else -1
	for fallback in defaults:
		if int(fallback) != first_default and code == int(fallback):
			return true
	return not binds.has(action) and defaults.has(code)


func _is_action_down(action: String, defaults: Array) -> bool:
	var binds: Dictionary = GameState.get_keybinds()
	if binds.has(action) and Input.is_key_pressed(int(binds[action])):
		return true
	var first_default := int(defaults[0]) if not defaults.is_empty() else -1
	for fallback in defaults:
		if int(fallback) != first_default and Input.is_key_pressed(int(fallback)):
			return true
	if not binds.has(action):
		for fallback in defaults:
			if Input.is_key_pressed(int(fallback)):
				return true
	return false


func _process_held_movement(delta: float) -> void:
	var direction := 0
	if _is_action_down("move_left", [KEY_A, KEY_LEFT]):
		direction = -1
	elif _is_action_down("move_right", [KEY_D, KEY_RIGHT]):
		direction = 1

	if direction != horizontal_hold_direction:
		horizontal_hold_direction = direction
		horizontal_repeat_clock = 0.16
	elif direction != 0:
		horizontal_repeat_clock -= delta
		if horizontal_repeat_clock <= 0.0:
			player_board.move(direction, 0)
			horizontal_repeat_clock = 0.055
	else:
		horizontal_repeat_clock = 0.0

	if _is_action_down("soft_drop", [KEY_S, KEY_DOWN]):
		soft_drop_repeat_clock -= delta
		if soft_drop_repeat_clock <= 0.0:
			player_board.soft_drop()
			soft_drop_repeat_clock = 0.055
	else:
		soft_drop_repeat_clock = 0.0


func _player_hard_drop() -> void:
	AudioManager.play_sfx("block_lock")
	var result := player_board.hard_drop()
	if bool(result.get("overflow", false)):
		_finish("defeat", "board_overflow")
		return
	if int(result.get("lines", 0)) > 0:
		_on_clear(true, int(result["lines"]))
	if player_view != null:
		player_view.refresh()


func _run_bot_turn() -> void:
	var mistake_chance: float = float(bot_cfg.get("mistake_chance", 0.15))
	var plan := bot_board.best_ai_placement(mistake_chance)
	var result := bot_board.apply_ai_plan(plan)
	if bool(result.get("overflow", false)):
		_finish("victory", "opponent_overflow")
		return
	if int(result.get("lines", 0)) > 0:
		_on_clear(false, int(result["lines"]))
	if bot_view != null:
		bot_view.refresh()


func _on_clear(player: bool, lines: int) -> void:
	var side := "player" if player else "bot"
	var score := PixelScoreRules.score_for_lines(lines)
	var side_effects: Dictionary = effects[side]

	if float(side_effects["focus"]) > 0.0:
		score = int(round(float(score) * float(ItemCatalog.get_by_id("focus_potion").get("strength", 1.10))))
	if float(side_effects["clover"]) > 0.0:
		score += int(ItemCatalog.get_by_id("lucky_clover").get("bonus_score", 40))
		side_effects["clover"] = 0.0
	if int(side_effects["curse"]) > 0:
		score = int(floor(float(score) * float(ItemCatalog.get_by_id("curse_potion").get("strength", 0.75))))
		side_effects["curse"] = int(side_effects["curse"]) - 1

	AudioManager.play_sfx("line_clear")
	if player:
		player_score += score
	else:
		bot_score += score

	for i in range(lines):
		attack_queue.append(side)
	_play_attack_queue()

	var winner := ""
	if player and player_score >= target_score:
		winner = "victory"
	elif not player and bot_score >= target_score:
		winner = "defeat"

	if winner != "":
		resolving_attack = true
		await _wait_for_attack_queue()
		if battle_active:
			_finish(winner, "target_reached")


func _wait_for_attack_queue() -> void:
	while attack_running or not attack_queue.is_empty():
		await get_tree().create_timer(0.05).timeout


func _play_attack_queue() -> void:
	if attack_running or attack_queue.is_empty():
		return
	attack_running = true
	var source: String = attack_queue.pop_front()
	AudioManager.play_sfx("attack")

	var attacker: AnimatedSprite2D = player_sprite if source == "player" else enemy_sprite
	var defender: AnimatedSprite2D = enemy_sprite if source == "player" else player_sprite

	var animation_wait := 0.22

	if is_instance_valid(attacker) and attacker.sprite_frames != null:
		if attacker.sprite_frames.has_animation("attack"):
			attacker.play("attack")
			animation_wait = maxf(animation_wait, _sprite_animation_duration(attacker, "attack"))
		else:
			_punch_tween(attacker)

	if is_instance_valid(defender) and defender.sprite_frames != null:
		var hurt_animation := ""
		if defender.sprite_frames.has_animation("damage"):
			hurt_animation = "damage"
		elif defender.sprite_frames.has_animation("hurt"):
			hurt_animation = "hurt"

		if hurt_animation != "":
			defender.play(hurt_animation)
			animation_wait = maxf(animation_wait, _sprite_animation_duration(defender, hurt_animation))
		else:
			_hurt_tween(defender)
			animation_wait = maxf(animation_wait, 0.22)

	await get_tree().create_timer(animation_wait).timeout

	if is_instance_valid(attacker) and attacker.sprite_frames != null:
		if attacker.sprite_frames.has_animation("idle"):
			attacker.play("idle")
	if is_instance_valid(defender) and defender.sprite_frames != null:
		if defender.sprite_frames.has_animation("idle"):
			defender.play("idle")

	attack_running = false
	_play_attack_queue()


func _sprite_animation_duration(sprite: AnimatedSprite2D, animation_name: StringName) -> float:
	if not is_instance_valid(sprite) or sprite.sprite_frames == null:
		return 0.0
	if not sprite.sprite_frames.has_animation(animation_name):
		return 0.0

	var frame_count := sprite.sprite_frames.get_frame_count(animation_name)
	var animation_fps := sprite.sprite_frames.get_animation_speed(animation_name)
	var playback_speed := maxf(0.01, absf(sprite.speed_scale))
	return float(frame_count) / maxf(1.0, animation_fps * playback_speed)


func _reduce_motion() -> bool:
	var s: Dictionary = GameState.data.get("settings", {})
	return bool(s.get("reduce_motion", false))


func _punch_tween(node: Node2D) -> void:
	if _reduce_motion():
		return
	var start := node.position
	var t := create_tween()
	t.tween_property(node, "position", start + Vector2(10, 0), 0.08)
	t.tween_property(node, "position", start, 0.08)


func _hurt_tween(node: Node2D) -> void:
	if _reduce_motion():
		return
	var start := node.position
	var t := create_tween()
	t.tween_property(node, "position", start + Vector2(-8, 0), 0.05)
	t.tween_property(node, "position", start + Vector2(6, 0), 0.05)
	t.tween_property(node, "position", start, 0.05)
	t.tween_property(node, "modulate", Color(1.0, 0.45, 0.45, 1.0), 0.04)
	t.tween_property(node, "modulate", Color.WHITE, 0.10)


func _use_player_item(slot: int) -> void:
	var loadout: Array = GameState.data.get("loadout", ["", "", ""])
	if slot < 0 or slot >= loadout.size():
		_show_feedback("NO SKILL EQUIPPED IN SLOT %d." % (slot + 1))
		AudioManager.play_sfx("ui_click")
		return

	var item_id := str(loadout[slot]).strip_edges()
	if item_id.is_empty():
		_show_feedback("NO SKILL EQUIPPED IN SLOT %d." % (slot + 1))
		AudioManager.play_sfx("ui_click")
		return

	_activate_item(item_id, true)


func _activate_item(item_id: String, player: bool) -> bool:
	var defs: Dictionary = ItemCatalog.get_by_id(item_id)
	if defs.is_empty():
		if player:
			_show_feedback("THIS SKILL IS NOT AVAILABLE.")
		return false
	var user := "player" if player else "bot"
	var target := "bot" if player else "player"
	var inventory: Dictionary = player_items if player else bot_items
	var cooldowns: Dictionary = player_cooldowns if player else bot_cooldowns
	var available_count := int(inventory.get(item_id, 0))
	var cooldown_left := float(cooldowns.get(item_id, 0.0))

	if available_count <= 0:
		if player:
			_show_feedback("NO %s USES LEFT." % str(defs.get("name", item_id)).to_upper())
			AudioManager.play_sfx("ui_click")
		return false
	if cooldown_left > 0.0:
		if player:
			_show_feedback("%s IS ON COOLDOWN: %d SEC." % [str(defs.get("name", item_id)).to_upper(), int(ceil(cooldown_left))])
			AudioManager.play_sfx("ui_click")
		return false

	inventory[item_id] = int(inventory[item_id]) - 1
	cooldowns[item_id] = float(defs["cooldown"])

	if player:
		var saved_inventory: Dictionary = GameState.data.get("inventory", {})
		saved_inventory[item_id] = maxi(0, int(saved_inventory.get(item_id, 0)) - 1)
		GameState.data["inventory"] = saved_inventory
		GameState.save_game()

	var target_effects: Dictionary = effects[target]
	var own_effects: Dictionary = effects[user]
	var blocked := false
	var effect_name := str(defs.get("effect", ""))

	if effect_name in ["curse", "smoke", "ice"]:
		if int(target_effects["shield"]) > 0:
			target_effects["shield"] = int(target_effects["shield"]) - 1
			blocked = true
		elif str(defs.get("stack_mode", "refresh")) == "add_capped":
			target_effects[effect_name] = mini(int(target_effects[effect_name]) + int(defs.get("affected_clears", 1)), int(defs.get("stack_limit", 4)))
		else:
			target_effects[effect_name] = minf(maxf(float(target_effects[effect_name]), float(defs.get("duration", 0.0))), float(defs.get("stack_limit", defs.get("duration", 0.0))))
	elif effect_name == "shield":
		own_effects["shield"] = mini(int(own_effects["shield"]) + 1, int(defs.get("stack_limit", 3)))
	elif effect_name in ["focus", "clover"]:
		own_effects[effect_name] = minf(maxf(float(own_effects[effect_name]), float(defs.get("duration", 0.0))), float(defs.get("stack_limit", defs.get("duration", 0.0))))

	if blocked:
		_show_feedback("GUARDIAN SHIELD BLOCKED %s!" % item_id.replace("_", " ").to_upper(), 1.25)
	else:
		var side_name := "RABBITZ" if player else ChapterData.enemy_for(chapter).to_upper()
		_show_feedback("%s USED %s!" % [side_name, str(defs.get("name", item_id)).to_upper()], 1.25)

	if player:
		AudioManager.play_sfx("skill")
	_refresh()
	return true


var feedback_time_left: float = 0.0


func _show_feedback(message: String, duration: float = 1.25) -> void:
	if feedback_label == null:
		return
	feedback_label.text = message
	feedback_label.visible = true
	feedback_time_left = maxf(0.1, duration)


func _tick_feedback(delta: float) -> void:
	if feedback_label == null or feedback_time_left <= 0.0:
		return
	feedback_time_left = maxf(0.0, feedback_time_left - delta)
	if feedback_time_left <= 0.0:
		feedback_label.text = ""
		feedback_label.visible = false


func _bot_try_item() -> void:
	var options: Array[String] = []
	if player_score >= int(float(target_score) * 0.60):
		options = ["curse_potion", "ice_trap", "smoke_bomb"]
	elif bot_score >= int(float(target_score) * 0.60):
		options = ["focus_potion", "lucky_clover"]
	elif player_score > bot_score and int(effects["bot"]["shield"]) == 0:
		options = ["guardian_shield", "focus_potion"]
	else:
		options = ["focus_potion", "guardian_shield", "lucky_clover"]
	options.shuffle()
	for item_id: String in options:
		if _activate_item(item_id, false):
			break


func _tick_effects(delta: float) -> void:
	for key in player_cooldowns.keys():
		player_cooldowns[key] = maxf(0.0, float(player_cooldowns[key]) - delta)
	for key in bot_cooldowns.keys():
		bot_cooldowns[key] = maxf(0.0, float(bot_cooldowns[key]) - delta)
	for side in ["player", "bot"]:
		var values: Dictionary = effects[side]
		for key in ["smoke", "ice", "focus", "clover"]:
			values[key] = maxf(0.0, float(values[key]) - delta)


func _slow_multiplier(side: String) -> float:
	return 1.65 if float(effects[side]["smoke"]) > 0.0 else 1.0


func _refresh() -> void:
	var total_sec := int(ceil(remaining_time))
	var minutes := int(floori(float(total_sec) / 60.0))
	var seconds := total_sec % 60
	_set_label_text(timer_label, "TIME %02d:%02d" % [minutes, seconds])

	_set_label_text(player_score_label, "SCORE %s" % _format_number(player_score))
	_set_label_text(bot_score_label, "SCORE %s" % _format_number(bot_score))

	if player_hold_container != null:
		_render_preview(player_hold_container, player_board.held_type)
	if player_next_container != null:
		var next_info := player_board.get_next_info()
		_render_preview(player_next_container, str(next_info.get("type", "")))

	if bot_hold_container != null:
		_render_preview(bot_hold_container, bot_board.held_type)
	if bot_next_container != null:
		var bot_next := bot_board.get_next_info()
		_render_preview(bot_next_container, str(bot_next.get("type", "")))

	var loadout: Array = GameState.data.get("loadout", ["", "", ""])
	for i in range(mini(3, player_skill_slots.size())):
		var item_id := str(loadout[i]) if i < loadout.size() else ""
		_update_skill_slot(player_skill_slots[i], item_id, int(player_items.get(item_id, 0)), float(player_cooldowns.get(item_id, 0.0)), i + 1)

	var bot_pool := ["curse_potion", "smoke_bomb", "guardian_shield"]
	for i in range(mini(3, bot_skill_slots.size())):
		var item_id: String = str(bot_pool[i])
		_update_skill_slot(bot_skill_slots[i], item_id, int(bot_items.get(item_id, 0)), float(bot_cooldowns.get(item_id, 0.0)), i + 1)


func _update_skill_slot(slot: Dictionary, item_id: String, count: int, cooldown: float, num: int) -> void:
	var icon := slot.get("icon") as TextureRect
	var name_lbl := slot.get("name") as Label
	var count_lbl := slot.get("count") as Label
	var binds: Dictionary = GameState.get_keybinds()
	var action_name := "skill_%d" % num
	var key_name := OS.get_keycode_string(int(binds.get(action_name, GameState.KEY_DEFAULTS.get(action_name, 0))))

	if item_id == "" or count <= 0:
		if icon != null:
			icon.texture = null
		if name_lbl != null:
			name_lbl.text = "[%s] EMPTY" % key_name
		if count_lbl != null:
			count_lbl.text = ""
		return

	var defs: Dictionary = ItemCatalog.get_by_id(item_id)
	var icon_path := str(defs.get("icon", ""))
	if icon != null:
		if ResourceLoader.exists(icon_path):
			icon.texture = load(icon_path) as Texture2D
		else:
			icon.texture = null

	var display_name := str(defs.get("name", item_id.replace("_", " "))).to_upper()
	if cooldown > 0.0:
		if name_lbl != null:
			name_lbl.text = "[%s] %s (%ds)" % [key_name, display_name, int(ceil(cooldown))]
		if icon != null:
			icon.modulate = Color(0.5, 0.5, 0.5, 0.7)
	else:
		if name_lbl != null:
			name_lbl.text = "[%s] %s" % [key_name, display_name]
		if icon != null:
			icon.modulate = Color.WHITE
	if count_lbl != null:
		count_lbl.text = "x%d" % count


func _render_preview(container: Control, piece_type: String) -> void:
	if not is_instance_valid(container):
		return
	var preview_id := container.get_instance_id()
	if str(_preview_piece_cache.get(preview_id, "__unset__")) == piece_type:
		return
	_preview_piece_cache[preview_id] = piece_type
	TetrisBoardView.render_piece_preview(container, piece_type, 16.0)


func _toggle_pause() -> void:
	if not battle_active or pause_overlay == null:
		return
	paused = not paused
	pause_overlay.visible = paused


func _on_pause_settings_requested() -> void:
	pass


func _quit_battle() -> void:
	battle_active = false
	get_tree().change_scene_to_file("res://scenes/ui/village_hub.tscn")


func _finish(outcome: String, reason: String) -> void:
	if not battle_active:
		return
	battle_active = false

	while attack_running or not attack_queue.is_empty():
		await get_tree().create_timer(0.05).timeout

	var opponent_name := ChapterData.enemy_for(chapter)
	var result_nickname := str(GameState.data.get("nickname", "")).strip_edges()
	if result_nickname.is_empty():
		result_nickname = "RABBITZ"

	GameState.data["last_result"] = {
		"outcome": outcome,
		"reason": reason,
		"chapter": chapter,
		"opponent": opponent_name,
		"nickname": result_nickname,
		"player_score": player_score,
		"bot_score": bot_score,
		"target": target_score,
		"duration": ChapterData.BATTLE_TIME - remaining_time,
		"reward": 50 if outcome == "victory" else 0
	}

	if outcome == "victory":
		GameState.complete_chapter(chapter)
		GameState.data["currency"] = int(GameState.data.get("currency", 0)) + 50
	GameState.save_game()

	if outcome == "victory":
		AudioManager.play_music_cue("victory")
	elif outcome == "defeat":
		AudioManager.play_music_cue("defeat")

	# Chapter 5 concludes with the story ending, then the battle-results summary.
	# Chapters 1-4 show the reward first, followed by the same results summary.
	if outcome == "victory" and chapter == 5:
		if is_instance_valid(enemy_sprite) and enemy_sprite.sprite_frames != null and enemy_sprite.sprite_frames.has_animation("death"):
			enemy_sprite.play("death")
			await enemy_sprite.animation_finished
		get_tree().change_scene_to_file("res://scenes/ui/ending.tscn")
	elif outcome == "victory":
		get_tree().change_scene_to_file("res://scenes/ui/rewards.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/ui/defeat.tscn")


func _format_number(val: int) -> String:
	var s := str(val)
	if s.length() <= 3:
		return s
	return s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)
