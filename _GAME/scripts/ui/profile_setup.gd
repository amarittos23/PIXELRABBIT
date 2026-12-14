extends Control

@onready var name_input: LineEdit = $NicknameInput
@onready var message: Label = $Message

func _ready() -> void:
	name_input.text_submitted.connect(_submit)
	$BeginButton.pressed.connect(_save)
	$BackButton.pressed.connect(_back)
	name_input.grab_focus()

func _submit(value: String) -> void:
	name_input.text = value
	_save()

func _save() -> void:
	if not GameState.set_nickname(name_input.text):
		message.text = "Nickname must contain 2 to 16 characters."
		return
	get_tree().change_scene_to_file("res://scenes/ui/village_hub.tscn")

func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
