extends Control
class_name BattlePauseOverlay

signal resume_requested
signal retry_requested
signal quit_requested
signal settings_requested

@export var settings_scene_path: String = "res://scenes/ui/settings.tscn"
@export var open_settings_overlay_directly: bool = true

var _settings_instance: Node = null


func _ready() -> void:
	clip_contents = false

	var panel := get_node_or_null("PausePanel") as Control
	if panel != null:
		panel.clip_contents = false

	# RESUME BUTTON
	var resume_button := _find_button([
		"PausePanel/ResumeButton",
		"ResumeButton"
	])

	# RETRY BUTTON
	var retry_button := _find_button([
		"PausePanel/RetryButton2",
		"PausePanel/RetryButton",
		"RetryButton2",
		"RetryButton"
	])

	# QUIT BUTTON
	var quit_button := _find_button([
		"PausePanel/QuitButton",
		"QuitButton"
	])

	# SETTINGS BUTTON
	var setting_button := _find_button([
		"PausePanel/SettingButton",
		"PausePanel/SettingsButton",
		"SettingButton",
		"SettingsButton"
	])

	# CONNECT BUTTONS

	if resume_button == null:
		push_error("Battle Pause: ResumeButton is missing.")
	else:
		_bind_button(resume_button, _on_resume_pressed)

	if retry_button == null:
		push_error("Battle Pause: RetryButton2 is missing.")
	else:
		_bind_button(retry_button, _on_retry_pressed)

	if quit_button == null:
		push_error("Battle Pause: QuitButton is missing.")
	else:
		_bind_button(quit_button, _on_quit_pressed)

	if setting_button == null:
		push_error("Battle Pause: SettingButton is missing.")
	else:
		_bind_button(setting_button, _on_settings_pressed)


func _find_button(paths: Array[String]) -> BaseButton:
	for path in paths:
		var node := get_node_or_null(path)

		if node is BaseButton:
			return node as BaseButton

	return null


func _bind_button(button: BaseButton, callback: Callable) -> void:
	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)

	if not button.mouse_entered.is_connected(_on_button_hover):
		button.mouse_entered.connect(_on_button_hover)


# ==================================================
# RESUME
# ==================================================

func _on_resume_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	resume_requested.emit()


# ==================================================
# RETRY
# ==================================================

func _on_retry_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	retry_requested.emit()


# ==================================================
# QUIT
# ==================================================

func _on_quit_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	quit_requested.emit()


# ==================================================
# SETTINGS
# ==================================================

func _on_settings_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	settings_requested.emit()

	if not open_settings_overlay_directly:
		return

	if _settings_instance != null and is_instance_valid(_settings_instance):
		return

	if ResourceLoader.exists(settings_scene_path):
		var packed := load(settings_scene_path) as PackedScene

		if packed != null:
			_settings_instance = packed.instantiate()
			add_child(_settings_instance)

			_settings_instance.tree_exited.connect(
				_on_settings_closed
			)


func _on_settings_closed() -> void:
	_settings_instance = null


# ==================================================
# BUTTON HOVER SOUND
# ==================================================

func _on_button_hover() -> void:
	AudioManager.play_sfx("ui_hover")
