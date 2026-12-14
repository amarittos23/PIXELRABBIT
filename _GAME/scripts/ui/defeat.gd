extends Control

@onready var title_label: Label = $ResultPanel/TitleLabel
@onready var retry_button: TextureButton = $ResultPanel/RetryButton
@onready var village_button: TextureButton = $ResultPanel/VillageButton


func _ready() -> void:
	AudioManager.play_music("adventure")
	retry_button.pressed.connect(_retry)
	village_button.pressed.connect(_back_to_village)

	var result: Dictionary = GameState.data.get("last_result", {})
	if str(result.get("outcome", "defeat")) == "draw":
		title_label.text = "BATTLE DRAW"
	else:
		title_label.text = "YOU'VE BEEN
		DEFEATED"


func _retry() -> void:
	var result: Dictionary = GameState.data.get("last_result", {})
	var chapter := clampi(int(result.get("chapter", GameState.data.get("current_chapter", 1))), 1, 5)
	GameState.data["current_chapter"] = chapter
	GameState.save_game()
	get_tree().change_scene_to_file("res://scenes/gameplay/battle_arena.tscn")


func _back_to_village() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/village_hub.tscn")
