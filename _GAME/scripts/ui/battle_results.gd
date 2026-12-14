
extends Control

# ============================================================
# PIXELRABBIT - BATTLE RESULTS
# Godot 4.7
# ============================================================

const CHAPTER_NAMES: Array[String] = [
	"Whispering Woods",
	"Hollow Cave",
	"Forgotten Village",
	"Frostfall Shrine",
	"Dark Keep"
]

const ENEMY_NODE_NAMES: Array[String] = [
	"MossSlime",
	"CaveWraith",
	"RuinGoblin",
	"IceElemental",
	"Villain"
]

const STORY_SCENE: String = "res://scenes/ui/story_dialogue.tscn"
const CREDITS_SCENE: String = "res://scenes/ui/credits.tscn"
const MAP_SCENE: String = "res://scenes/ui/adventure_map.tscn"


# ============================================================
# BATTLE RESULT DATA
# ============================================================

var current_chapter: int = 1
var player_won: bool = false

# True if the scene has a dedicated NextButton.
# Otherwise, RewardsButton will be used as the Next button.
var using_rewards_as_next: bool = false


# ============================================================
# INITIALIZATION
# ============================================================

func _ready() -> void:
	AudioManager.play_music("adventure")

	var result: Dictionary = GameState.data.get(
		"last_result",
		{}
	)

	current_chapter = clampi(
		int(
			result.get(
				"chapter",
				GameState.data.get("current_chapter", 1)
			)
		),
		1,
		5
	)

	var outcome: String = str(
		result.get("outcome", "defeat")
	)

	player_won = outcome == "victory"

	var player_name: String = str(
		result.get(
			"nickname",
			GameState.data.get("nickname", "RABBITZ")
		)
	)

	var opponent: String = str(
		result.get(
			"opponent",
			ChapterData.enemy_for(current_chapter)
		)
	)

	var player_score: int = int(
		result.get("player_score", 0)
	)

	var bot_score: int = int(
		result.get("bot_score", 0)
	)

	var target: int = int(
		result.get(
			"target",
			ChapterData.target_for(current_chapter)
		)
	)

	var duration: float = maxf(
		0.0,
		float(result.get("duration", 0.0))
	)

	var total_seconds: int = int(floorf(duration))
	var minutes: int = int(floori(float(total_seconds) / 60.0))
	var seconds: int = total_seconds % 60

	# --------------------------------------------------------
	# TITLE
	# --------------------------------------------------------

	$ResultsPanel/Title.text = "BATTLE RESULTS"

	$ResultsPanel/ChapterName.text = (
		"CHAPTER %d — %s"
		% [
			current_chapter,
			CHAPTER_NAMES[current_chapter - 1].to_upper()
		]
	)

	# --------------------------------------------------------
	# BATTLE SUMMARY
	# --------------------------------------------------------

	$ResultsPanel/Summary.text = (
		"[left]"
		+ "PLAYER: %s\n" % player_name.to_upper()
		+ "OPPONENT: %s\n" % opponent.to_upper()
		+ "RABBITZ SCORE: %s\n" % _format_number(player_score)
		+ "ENEMY SCORE: %s\n" % _format_number(bot_score)
		+ "TARGET SCORE: %s\n" % _format_number(target)
		+ "TIME PLAYED: %02d:%02d\n\n" % [minutes, seconds]
		+ "RESULT: %s" % (
			"CHAPTER CLEARED" if player_won else "TRY AGAIN"
		)
		+ "[/left]"
	)

	# --------------------------------------------------------
	# REWARD NOTICE
	# --------------------------------------------------------

	if player_won and current_chapter == 5:

		$ResultsPanel/RewardNotice.text = (
			"THE HEARTLIGHT IS RESTORED — GREENHAVEN IS SAFE!"
		)

	elif player_won:

		$ResultsPanel/RewardNotice.text = (
			"CHAPTER COMPLETE — CHAPTER %d IS AVAILABLE"
			% (current_chapter + 1)
		)

	else:

		$ResultsPanel/RewardNotice.text = (
			"THE CHAPTER IS NOT COMPLETE YET. TRY AGAIN!"
		)

	# --------------------------------------------------------
	# ENEMY PRESENTATION
	# --------------------------------------------------------

	_show_enemy(current_chapter, player_won)

	# --------------------------------------------------------
	# BUTTONS
	# --------------------------------------------------------

	_setup_buttons()


# ============================================================
# BUTTON SETUP
# ============================================================

func _setup_buttons() -> void:

	var retry_button := get_node_or_null(
		"ResultsPanel/RetryButton"
	) as BaseButton

	var next_button := get_node_or_null(
		"ResultsPanel/NextButton"
	) as BaseButton

	var rewards_button := get_node_or_null(
		"ResultsPanel/RewardsButton"
	) as BaseButton

	var map_button := get_node_or_null(
		"ResultsPanel/MapButton"
	) as BaseButton

	# --------------------------------------------------------
	# NEXT BUTTON FALLBACK
	#
	# If your existing scene does not have NextButton,
	# RewardsButton will serve as the Next button.
	# --------------------------------------------------------

	using_rewards_as_next = false

	if next_button == null and rewards_button != null:

		next_button = rewards_button
		rewards_button = null

		using_rewards_as_next = true

	# --------------------------------------------------------
	# REPLAY BUTTON
	# --------------------------------------------------------

	if retry_button != null:

		_disconnect_if_connected(retry_button, _next)
		_disconnect_if_connected(retry_button, _credits)
		_disconnect_if_connected(retry_button, _map)

		if not retry_button.pressed.is_connected(_retry):
			retry_button.pressed.connect(_retry)

		_set_button_label(
			"ResultsPanel/RetryButton/Label",
			"RETRY"
		)

	# --------------------------------------------------------
	# NEXT CHAPTER BUTTON
	# --------------------------------------------------------

	if next_button != null:

		# Prevent an old connection from restarting the chapter.
		_disconnect_if_connected(next_button, _retry)
		_disconnect_if_connected(next_button, _credits)
		_disconnect_if_connected(next_button, _map)

		if not next_button.pressed.is_connected(_next):
			next_button.pressed.connect(_next)

		if player_won:

			next_button.disabled = false

			if current_chapter < 5:
				_set_next_button_label("NEXT CHAPTER")
			elif using_rewards_as_next:
				_set_next_button_label("CREDITS")
			else:
				_set_next_button_label("ADVENTURE MAP")

		else:

			next_button.disabled = true

			_set_next_button_label("NEXT LOCKED")

	else:

		push_error(
			"Battle Results: NextButton and RewardsButton are missing."
		)

	# --------------------------------------------------------
	# CREDITS BUTTON
	# --------------------------------------------------------

	if rewards_button != null:

		_disconnect_if_connected(rewards_button, _retry)
		_disconnect_if_connected(rewards_button, _next)
		_disconnect_if_connected(rewards_button, _map)

		if not rewards_button.pressed.is_connected(_credits):
			rewards_button.pressed.connect(_credits)

		_set_button_label(
			"ResultsPanel/RewardsButton/Label",
			"CREDITS"
		)

	# --------------------------------------------------------
	# MAP BUTTON
	# --------------------------------------------------------

	if map_button != null:

		_disconnect_if_connected(map_button, _retry)
		_disconnect_if_connected(map_button, _next)
		_disconnect_if_connected(map_button, _credits)

		if not map_button.pressed.is_connected(_map):
			map_button.pressed.connect(_map)

		_set_button_label(
			"ResultsPanel/MapButton/Label",
			"ADVENTURE MAP"
		)


# ============================================================
# BUTTON LABEL HELPERS
# ============================================================

func _set_next_button_label(value: String) -> void:

	var path: String

	if using_rewards_as_next:
		path = "ResultsPanel/RewardsButton/Label"
	else:
		path = "ResultsPanel/NextButton/Label"

	_set_button_label(path, value)


func _set_button_label(path: String, value: String) -> void:

	var label := get_node_or_null(path) as Label

	if label != null:
		label.text = value


# ============================================================
# SIGNAL CLEANUP
# ============================================================

func _disconnect_if_connected(
	button: BaseButton,
	callback: Callable
) -> void:

	if button.pressed.is_connected(callback):
		button.pressed.disconnect(callback)


# ============================================================
# NEXT CHAPTER
# ============================================================

func _next() -> void:

	# Only winning players can advance.
	if not player_won:
		return

	# --------------------------------------------------------
	# CHAPTER 5 - FINAL CHAPTER
	# --------------------------------------------------------

	if current_chapter >= 5:

		if using_rewards_as_next:
			_credits()
		else:
			_map()

		return

	# --------------------------------------------------------
	# CHAPTERS 1-4
	# --------------------------------------------------------

	var next_chapter: int = current_chapter + 1

	print(
		"PIXELRABBIT: UNLOCKING CHAPTER %d"
		% next_chapter
	)

	# Unlock the next chapter.
	if not GameState.is_unlocked(next_chapter):
		GameState.unlock_chapter(next_chapter)

	# Update the selected chapter.
	GameState.data["current_chapter"] = next_chapter

	# Save progression.
	GameState.save_game()

	# Open the NEXT chapter's story dialogue.
	# This does not replay the previous battle.
	var error: Error = get_tree().change_scene_to_file(
		STORY_SCENE
	)

	if error != OK:
		push_error(
			"Could not open next chapter story: %d"
			% error
		)


# ============================================================
# REPLAY CURRENT CHAPTER
# ============================================================

func _retry() -> void:

	GameState.data["current_chapter"] = current_chapter

	GameState.save_game()

	# Replay the CURRENT chapter intentionally.
	var error: Error = get_tree().change_scene_to_file(
		STORY_SCENE
	)

	if error != OK:
		push_error(
			"Could not replay chapter: %d"
			% error
		)


# ============================================================
# CREDITS
# ============================================================

func _credits() -> void:

	var error: Error = get_tree().change_scene_to_file(
		CREDITS_SCENE
	)

	if error != OK:
		push_error(
			"Could not open Credits: %d"
			% error
		)


# ============================================================
# ADVENTURE MAP
# ============================================================

func _map() -> void:

	var error: Error = get_tree().change_scene_to_file(
		MAP_SCENE
	)

	if error != OK:
		push_error(
			"Could not return to Adventure Map: %d"
			% error
		)


# ============================================================
# ENEMY PRESENTATION
# ============================================================

func _show_enemy(chapter: int, won: bool) -> void:

	for index in range(ENEMY_NODE_NAMES.size()):

		var sprite := get_node_or_null(
			ENEMY_NODE_NAMES[index]
		) as AnimatedSprite2D

		if sprite == null:
			continue

		sprite.visible = index == chapter - 1

		if not sprite.visible:
			continue

		if sprite.sprite_frames == null:
			continue

		if won and sprite.sprite_frames.has_animation("death"):

			sprite.play("death")

		elif sprite.sprite_frames.has_animation("idle"):

			sprite.play("idle")


# ============================================================
# NUMBER FORMATTING
# ============================================================

func _format_number(value: int) -> String:

	var value_text: String = str(value)

	if value_text.length() <= 3:
		return value_text

	return (
		value_text.substr(0, value_text.length() - 3)
		+ ","
		+ value_text.substr(value_text.length() - 3)
	)
