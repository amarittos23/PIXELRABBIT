extends Control

func _ready() -> void:
	AudioManager.play_music("adventure")
	$VillageTitle.text = "GREENHAVEN
VILLAGE"
	$WelcomeLabel.text = "Welcome, %s" % str(GameState.data.get("nickname", "Adventurer"))
	$ShopDestination.pressed.connect(_shop)
	$MapDestination.pressed.connect(_map)
	$MainMenuButton.pressed.connect(_menu)

func _shop() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")

func _map() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/adventure_map.tscn")

func _menu() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
