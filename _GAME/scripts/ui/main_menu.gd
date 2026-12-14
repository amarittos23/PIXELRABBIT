extends Control

const UI = preload("res://scripts/ui/ui_helpers.gd")
const FEEDBACK_DURATION := 2.0
const BUTTON_ACTIONS := {
	"NewGameButton": "new",
	"ContinueButton": "continue",
	"TutorialButton": "tutorial",
	"SettingsButton": "settings",
	"CreditsButton": "credits",
	"ExitButton": "exit"
}

var feedback_label: Label
var feedback_time_left := 0.0


func _ready() -> void:
	UI.background(self)
	feedback_label = get_node_or_null("FeedbackLabel") as Label
	if feedback_label != null:
		feedback_label.visible = false

	for node_name in BUTTON_ACTIONS:
		var btn := get_node_or_null(NodePath(str(node_name))) as TextureButton
		if btn == null:
			push_warning("Editable menu button missing from MainMenu scene: %s" % node_name)
			continue
		btn.pressed.connect(_menu_action.bind(str(BUTTON_ACTIONS[node_name])))
		btn.pressed.connect(func(): AudioManager.play_sfx("ui_click"))
		btn.mouse_entered.connect(func(): AudioManager.play_sfx("ui_hover"))
		btn.mouse_entered.connect(_set_button_tint.bind(btn, Color(1.16, 1.10, 0.88, 1.0)))
		btn.mouse_exited.connect(_set_button_tint.bind(btn, Color.WHITE))
		btn.button_down.connect(_set_button_tint.bind(btn, Color(0.82, 0.76, 0.63, 1.0)))
		btn.button_up.connect(_set_button_tint.bind(btn, Color(1.08, 1.03, 0.92, 1.0)))

	# A Continue attempt should always be clickable, even without a profile.
	var continue_button := get_node_or_null("ContinueButton") as BaseButton
	if continue_button != null:
		continue_button.disabled = false

	if has_node("MenuAnimations"):
		$MenuAnimations.animation_finished.connect(_on_menu_animation_finished)
		$MenuAnimations.play("intro")


func _process(delta: float) -> void:
	if feedback_time_left <= 0.0:
		return
	feedback_time_left = maxf(0.0, feedback_time_left - delta)
	if feedback_time_left <= 0.0 and feedback_label != null:
		feedback_label.visible = false
		feedback_label.text = ""


func _on_menu_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"intro" and has_node("MenuAnimations"):
		$MenuAnimations.play("background_breathe")


func _menu_action(action: String) -> void:
	match action:
		"new":
			GameState.start_new_game()
			get_tree().change_scene_to_file("res://scenes/ui/profile_setup.tscn")
		"continue":
			if str(GameState.data.get("nickname", "")).strip_edges().is_empty():
				_show_feedback("NO SAVED ACCOUNT FOUND. START A NEW GAME FIRST.")
				AudioManager.play_sfx("ui_click")
				return
			get_tree().change_scene_to_file("res://scenes/ui/village_hub.tscn")
		"tutorial":
			get_tree().change_scene_to_file("res://scenes/ui/tutorial.tscn")
		"settings":
			get_tree().change_scene_to_file("res://scenes/ui/settings.tscn")
		"credits":
			get_tree().change_scene_to_file("res://scenes/ui/credits.tscn")
		"exit":
			get_tree().quit()


func _show_feedback(message: String) -> void:
	if feedback_label == null:
		push_warning("Main Menu feedback label is missing: %s" % message)
		return
	feedback_label.text = message
	feedback_label.visible = true
	feedback_time_left = FEEDBACK_DURATION


func _set_button_tint(button: TextureButton, tint: Color) -> void:
	if is_instance_valid(button):
		button.modulate = tint
