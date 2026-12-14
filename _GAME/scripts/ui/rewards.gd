extends Control

const CHAPTER_NAMES: Array[String] = [
	"Whispering Woods",
	"Hollow Cave",
	"Forgotten Village",
	"Frostfall Shrine",
	"Dark Keep"
]


func _ready() -> void:
	AudioManager.play_music("adventure")
	var result: Dictionary = GameState.data.get("last_result", {})
	var chapter := clampi(int(result.get("chapter", 1)), 1, 5)
	var reward := int(result.get("reward", 50))
	$RewardPanel/RewardTitle.text = "CHAPTER %d COMPLETE" % chapter
	$RewardPanel/ChapterName.text = CHAPTER_NAMES[chapter - 1]
	$RewardPanel/RewardAmount.text = "+%d COINS" % reward
	$RewardPanel/TotalCoins.text = "YOUR PURSE: %d COINS" % int(GameState.data.get("currency", 0))

	if chapter < 5 and GameState.is_unlocked(chapter + 1):
		$RewardPanel/RewardMessage.text = "CHAPTER %d IS NOW AVAILABLE!\nYour battle record is ready to review." % (chapter + 1)
	else:
		$RewardPanel/RewardMessage.text = "Your reward has been added. Review your battle record next."

	var continue_button := $RewardPanel/ContinueButton as BaseButton
	continue_button.custom_minimum_size.x = maxf(continue_button.custom_minimum_size.x, 280.0)
	continue_button.pressed.connect(_continue)
	continue_button.pressed.connect(func(): AudioManager.play_sfx("ui_click"))

	var button_label := get_node_or_null("RewardPanel/ContinueButton/RewardMessage2") as Label
	if button_label != null:
		button_label.text = "VIEW RESULTS"
		button_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		button_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _continue() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/ui/battle_results.tscn")
	if error != OK:
		push_error("Could not open Battle Results: %d" % error)
