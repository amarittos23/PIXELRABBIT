
extends Control

# ============================================================
# PIXELRABBIT - ADVENTURE MAP
# Godot 4.7
# ============================================================

const CHAPTERS: Array[Dictionary] = [
	{"name": "Whispering Woods", "enemy": "Moss Slime"},
	{"name": "Hollow Cave", "enemy": "Cave Wraith"},
	{"name": "Forgotten Village", "enemy": "Ruin Goblin"},
	{"name": "Frostfall Shrine", "enemy": "Ice Golem"},
	{"name": "Dark Keep", "enemy": "VILLIAN"}
]

const VILLAGE_SCENE: String = "res://scenes/ui/village_hub.tscn"
const FEEDBACK_DURATION: float = 2.0


# ============================================================
# EDITABLE CHAPTER SETTINGS
# Select the ROOT node in the Inspector to edit these.
# ============================================================

@export_category("Chapter Settings")

@export_group("Chapter 1 - Whispering Woods")
@export var chapter_1_target: int = 1500
@export_multiline var chapter_1_description: String = "An overgrown forest path has fallen silent."

@export_group("Chapter 2 - Hollow Cave")
@export var chapter_2_target: int = 2000
@export_multiline var chapter_2_description: String = "A cold echo stirs beneath the hills."

@export_group("Chapter 3 - Forgotten Village")
@export var chapter_3_target: int = 2500
@export_multiline var chapter_3_description: String = "A broken settlement waits behind its gate."

@export_group("Chapter 4 - Frostfall Shrine")
@export var chapter_4_target: int = 3000
@export_multiline var chapter_4_description: String = "A shrine sleeps under unending winter."

@export_group("Chapter 5 - Dark Keep")
@export var chapter_5_target: int = 3500
@export_multiline var chapter_5_description: String = "The final shadow waits beyond the gates."


# ============================================================
# REFERENCES
# ============================================================

var chapter_cards: Array[Control] = []

var back_button: BaseButton
var feedback_label: Label

var feedback_time_left: float = 0.0


# ============================================================
# INITIALIZATION
# ============================================================

func _ready() -> void:
	print("PIXELRABBIT: ADVENTURE MAP READY")

	GameState.sync_chapter_progress()

	if not GameState.is_unlocked(1):
		GameState.unlock_chapter(1)

	back_button = find_child(
		"BackButton",
		true,
		false
	) as BaseButton

	if back_button == null:
		push_error("Adventure Map: BackButton is missing.")

	feedback_label = get_node_or_null(
		"MapFeedbackLabel"
	) as Label

	if feedback_label != null:
		feedback_label.visible = false

	chapter_cards.clear()

	for index in range(CHAPTERS.size()):
		var card := get_node_or_null(
			"Chapter%d" % (index + 1)
		) as Control

		chapter_cards.append(card)

	_refresh_chapters()


# ============================================================
# PROCESS
# ============================================================

func _process(delta: float) -> void:
	if feedback_time_left <= 0.0:
		return

	feedback_time_left = maxf(
		0.0,
		feedback_time_left - delta
	)

	if feedback_time_left <= 0.0 and feedback_label != null:
		feedback_label.visible = false
		feedback_label.text = ""


# ============================================================
# INPUT
# ============================================================

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return

	var mouse_event := event as InputEventMouseButton

	if not mouse_event.pressed:
		return

	if mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return

	# BACK BUTTON
	if back_button != null:
		if back_button.is_visible_in_tree():
			if _contains_viewport_point(
				back_button,
				mouse_event.position
			):
				get_viewport().set_input_as_handled()
				call_deferred("_back")
				return

	# CHAPTER CARDS
	for index in range(chapter_cards.size()):
		var card := chapter_cards[index]

		if card == null or not card.is_visible_in_tree():
			continue

		if not _contains_viewport_point(
			card,
			mouse_event.position
		):
			continue

		var chapter_number: int = index + 1

		get_viewport().set_input_as_handled()

		if not GameState.is_unlocked(chapter_number):
			var required_chapter: int = chapter_number - 1

			_show_feedback(
				"CHAPTER %d IS LOCKED — COMPLETE CHAPTER %d FIRST."
				% [chapter_number, required_chapter]
			)

			AudioManager.play_sfx("ui_click")
			return

		call_deferred("_enter", chapter_number)
		return


# ============================================================
# MOUSE POSITION CHECK
# ============================================================

func _contains_viewport_point(
	control: Control,
	viewport_position: Vector2
) -> bool:

	var local_position: Vector2 = (
		control.get_global_transform_with_canvas().affine_inverse()
		* viewport_position
	)

	return Rect2(
		Vector2.ZERO,
		control.size
	).has_point(local_position)


# ============================================================
# CHAPTER SETTINGS
# ============================================================

func _get_chapter_target(index: int) -> int:
	match index:
		0:
			return chapter_1_target
		1:
			return chapter_2_target
		2:
			return chapter_3_target
		3:
			return chapter_4_target
		4:
			return chapter_5_target

	return 0


func _get_chapter_description(index: int) -> String:
	match index:
		0:
			return chapter_1_description
		1:
			return chapter_2_description
		2:
			return chapter_3_description
		3:
			return chapter_4_description
		4:
			return chapter_5_description

	return "Description not set."


# ============================================================
# CHAPTER CARD LAYOUT FIX
#
# All positions are relative to their chapter card.
# These values prevent descriptions from overflowing.
# ============================================================


func _apply_chapter_card_layout(
	index: int,
	details: Label,
	status: Label,
	enter_button: BaseButton
) -> void:

	var card := details.get_parent() as Control

	if card == null:
		return

	# --------------------------------------------------------
	# DETAILS LABEL WIDTH AND FONT SIZE
	# --------------------------------------------------------

	var details_left: float = details.position.x
	var right_margin: float = 15.0
	var font_size: int = 10

	match index:
		0:
			# Chapter 1 - Whispering Woods
			details_left = 189.0
			right_margin = 15.0
			font_size = 11

		1:
			# Chapter 2 - Hollow Cave
			details_left = 180.0
			right_margin = 16.0
			font_size = 10

		2:
			# Chapter 3 - Forgotten Village
			details_left = 150.0
			right_margin = 14.0
			font_size = 9

		3:
			# Chapter 4 - Frostfall Shrine
			details_left = 150.0
			right_margin = 14.0
			font_size = 9

		4:
			# Chapter 5 - Dark Keep
			details_left = 240.0
			right_margin = 16.0
			font_size = 10

	# --------------------------------------------------------
	# KEEP DETAILS BELOW THE CHAPTER TITLE
	# --------------------------------------------------------

	var title := card.get_node_or_null("Title") as Label

	if title != null:
		details.position.y = maxf(
			details.position.y,
			title.position.y + title.size.y + 2.0
		)

	details.position.x = details_left

	var details_width: float = maxf(
		1.0,
		card.size.x - details_left - right_margin
	)

	# Keep description above the status/button row.
	var details_height: float = maxf(
		1.0,
		status.position.y - details.position.y - 4.0
	)

	details.size = Vector2(
		details_width,
		details_height
	)

	# Positive custom minimum width fixes the
	# Godot autowrap configuration warning.
	details.custom_minimum_size = Vector2(
		details_width,
		0.0
	)

	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	details.clip_text = true

	details.add_theme_font_size_override(
		"font_size",
		font_size
	)

	# --------------------------------------------------------
	# STATUS LABEL
	# Keep its original horizontal position.
	# Align its right edge with the button.
	# --------------------------------------------------------

	status.size.x = maxf(
		1.0,
		enter_button.position.x - status.position.x - 5.0
	)

	status.position.y = (
		enter_button.position.y
		+ (enter_button.size.y - status.size.y) / 2.0
	)

	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_OFF
	status.clip_text = true

	status.add_theme_font_size_override(
		"font_size",
		10
	)

	# --------------------------------------------------------
	# ENTER / LOCKED / REPLAY BUTTON LABEL
	# --------------------------------------------------------

	var enter_label := enter_button.get_node_or_null(
		"Details"
	) as Label

	if enter_label != null:

		# Fill the entire TextureButton.
		enter_label.position = Vector2.ZERO
		enter_label.size = enter_button.size

		enter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		enter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

		# Prevent LOCKED from wrapping into another line.
		enter_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		enter_label.clip_text = true

		enter_label.add_theme_font_size_override(
			"font_size",
			11
		)


# ============================================================
# REFRESH CHAPTER CARDS
# ============================================================

func _refresh_chapters() -> void:

	var completed: Array = GameState.data.get(
		"completed_chapters",
		[]
	)

	for index in range(chapter_cards.size()):

		var chapter_number: int = index + 1
		var card := chapter_cards[index]

		if card == null:
			push_error(
				"Chapter %d card is missing." % chapter_number
			)
			continue

		var chapter_data: Dictionary = CHAPTERS[index]

		var unlocked: bool = GameState.is_unlocked(
			chapter_number
		)

		var is_completed: bool = completed.has(
			chapter_number
		)

		# FIND UI NODES
		var title := card.get_node_or_null(
			"Title"
		) as Label

		var details := card.get_node_or_null(
			"Details"
		) as Label

		var status := card.get_node_or_null(
			"Status"
		) as Label

		var enter_button := card.get_node_or_null(
			"EnterButton"
		) as BaseButton

		var enter_label := card.get_node_or_null(
			"EnterButton/Details"
		) as Label

		# VALIDATE NODES
		if (
			title == null
			or details == null
			or status == null
			or enter_button == null
		):
			push_error(
				"Chapter %d has missing UI nodes."
				% chapter_number
			)
			continue

		# APPLY THE NEW LAYOUT
		_apply_chapter_card_layout(
			index,
			details,
			status,
			enter_button
		)

		# CHAPTER TITLE
		title.text = "CHAPTER %d — %s" % [
			chapter_number,
			str(chapter_data["name"])
		]

		# CHAPTER DETAILS
		var target_score: int = _get_chapter_target(index)

		var description: String = _get_chapter_description(
			index
		)

		details.text = "%s\nTARGET %s\n%s" % [
			str(chapter_data["enemy"]).to_upper(),
			_format_number(target_score),
			description
		]

		# COMPLETION STATUS
		if is_completed:

			status.text = "COMPLETE"

			status.add_theme_color_override(
				"font_color",
				Color(1.0, 0.82, 0.32, 1.0)
			)

			if enter_label != null:
				enter_label.text = "REPLAY"

		elif unlocked:

			status.text = "AVAILABLE"

			status.add_theme_color_override(
				"font_color",
				Color(0.20, 1.0, 0.30, 1.0)
			)

			if enter_label != null:
				enter_label.text = "ENTER"

		else:

			status.text = "LOCKED"

			status.add_theme_color_override(
				"font_color",
				Color(1.0, 0.25, 0.20, 1.0)
			)

			if enter_label != null:
				enter_label.text = "LOCKED"

		# BUTTON STATE
		enter_button.disabled = not unlocked

		# PREVENT LABELS FROM INTERCEPTING MOUSE INPUT
		for label in [title, details, status, enter_label]:
			if label != null:
				label.mouse_filter = Control.MOUSE_FILTER_IGNORE

		# ENEMY IDLE ANIMATION
		_play_enemy_idle(
			card.get_node_or_null("Enemy")
		)


# ============================================================
# ENEMY IDLE ANIMATION
# ============================================================

func _play_enemy_idle(enemy: Node) -> void:

	if enemy == null:
		return

	if enemy is AnimatedSprite2D:

		var sprite := enemy as AnimatedSprite2D

		if sprite.sprite_frames != null:
			if sprite.sprite_frames.has_animation("idle"):
				sprite.play("idle")

	elif enemy is Node2D:

		var animation := enemy.get_node_or_null(
			"AnimationPlayer"
		) as AnimationPlayer

		if animation != null:
			if animation.has_animation("idle"):
				animation.play("idle")


# ============================================================
# ENTER CHAPTER
# ============================================================

func _enter(chapter_number: int) -> void:

	if chapter_number < 1 or chapter_number > CHAPTERS.size():
		push_error("Invalid chapter number.")
		return

	if not GameState.is_unlocked(chapter_number):

		_show_feedback(
			"CHAPTER %d IS LOCKED." % chapter_number
		)

		AudioManager.play_sfx("ui_click")
		return

	GameState.data["current_chapter"] = chapter_number
	GameState.save_game()

	var error: Error = get_tree().change_scene_to_file(
		"res://scenes/ui/story_dialogue.tscn"
	)

	if error != OK:
		push_error(
			"Unable to open Story Dialogue: %d" % error
		)


# ============================================================
# FEEDBACK
# ============================================================

func _show_feedback(message: String) -> void:

	if feedback_label == null:
		push_warning(
			"Adventure Map feedback label is missing: %s"
			% message
		)
		return

	feedback_label.text = message
	feedback_label.visible = true

	feedback_time_left = FEEDBACK_DURATION


# ============================================================
# BACK TO VILLAGE
# ============================================================

func _back() -> void:

	var error: Error = get_tree().change_scene_to_file(
		VILLAGE_SCENE
	)

	if error != OK:
		push_error(
			"Could not return to Village Hub: %d" % error
		)


# ============================================================
# NUMBER FORMATTING
# ============================================================

func _format_number(value: int) -> String:

	var digits: String = str(value)
	var formatted: String = ""

	while digits.length() > 3:

		formatted = (
			"," + digits.substr(digits.length() - 3)
			+ formatted
		)

		digits = digits.substr(
			0,
			digits.length() - 3
		)

	return digits + formatted
