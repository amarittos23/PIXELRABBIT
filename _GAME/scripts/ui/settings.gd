extends Control

var music: float = 0.8
var sfx: float = 0.9
var fullscreen: bool = false
var auto_pause: bool = true
var reduce_motion: bool = false

var current_action := ""
var keybinds: Dictionary = {}


func _ready() -> void:
	var s: Dictionary = GameState.data.get("settings", {})

	music = clampf(float(s.get("music", 0.8)), 0.0, 1.0)
	sfx = clampf(float(s.get("sfx", 0.9)), 0.0, 1.0)
	fullscreen = bool(s.get("fullscreen", false))
	auto_pause = bool(s.get("auto_pause", true))
	reduce_motion = bool(s.get("reduce_motion", false))

	keybinds = GameState.get_keybinds()

	# Apply saved fullscreen preference.
	_apply_fullscreen()

	_refresh()

	# Audio controls.
	$MusicMinus.pressed.connect(_change_music.bind(-0.1))
	$MusicPlus.pressed.connect(_change_music.bind(0.1))
	$SfxMinus.pressed.connect(_change_sfx.bind(-0.1))
	$SfxPlus.pressed.connect(_change_sfx.bind(0.1))

	# Other settings.
	$FullscreenToggle.pressed.connect(_toggle_fs)
	$AutoPauseToggle.pressed.connect(_toggle_ap)
	$MotionToggle.pressed.connect(_toggle_motion)

	# Save and reset.
	$SaveButton.pressed.connect(_save)
	$ResetKeys.pressed.connect(_reset_keys)

	# Keybind buttons.
	for action in GameState.KEY_DEFAULTS:
		var btn := get_node_or_null(
			"Keybinds/" + str(action) + "/RebindButton"
		) as BaseButton

		if btn != null:
			btn.pressed.connect(_start_rebind.bind(str(action)))


# ==================================================
# FULLSCREEN
# ==================================================

func _apply_fullscreen() -> void:
	var target_mode := (
		DisplayServer.WINDOW_MODE_FULLSCREEN
		if fullscreen
		else DisplayServer.WINDOW_MODE_WINDOWED
	)

	DisplayServer.window_set_mode(target_mode)

	_update_fullscreen_state()


func _toggle_fs() -> void:
	var current_mode := DisplayServer.window_get_mode()

	var is_fullscreen := (
		current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)

	if is_fullscreen:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED
		)
	else:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN
		)

	# Wait for the window manager to process the change.
	await get_tree().process_frame

	_update_fullscreen_state()
	_refresh()

	print("Current window mode: ", DisplayServer.window_get_mode())
	print("Fullscreen: ", fullscreen)


func _update_fullscreen_state() -> void:
	var mode := DisplayServer.window_get_mode()

	fullscreen = (
		mode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)


# ==================================================
# REFRESH UI
# ==================================================

func _refresh() -> void:
	$MusicValue.text = "%d%%" % roundi(music * 100.0)
	$SfxValue.text = "%d%%" % roundi(sfx * 100.0)

	_update_fullscreen_state()

	$FullscreenToggle/Label.text = (
		"FULLSCREEN: " + ("ON" if fullscreen else "OFF")
	)

	$AutoPauseToggle/Label.text = (
		"AUTO-PAUSE: " + ("ON" if auto_pause else "OFF")
	)

	$MotionToggle/Label.text = (
		"REDUCE MOTION: " + ("ON" if reduce_motion else "OFF")
	)

	for action in GameState.KEY_DEFAULTS:
		var lbl := get_node_or_null(
			"Keybinds/" + str(action) + "/RebindButton/Value"
		) as Label

		if lbl != null:
			lbl.text = OS.get_keycode_string(
				int(keybinds.get(action, 0))
			)


# ==================================================
# AUDIO
# ==================================================

func _change_music(amount: float) -> void:
	music = clampf(music + amount, 0.0, 1.0)
	AudioManager.set_music_volume(music)
	_refresh()


func _change_sfx(amount: float) -> void:
	sfx = clampf(sfx + amount, 0.0, 1.0)
	AudioManager.set_sfx_volume(sfx)
	_refresh()


# ==================================================
# OTHER SETTINGS
# ==================================================

func _toggle_ap() -> void:
	auto_pause = not auto_pause
	_refresh()


func _toggle_motion() -> void:
	reduce_motion = not reduce_motion
	_refresh()


# ==================================================
# KEY REBINDING
# ==================================================

func _start_rebind(action: String) -> void:
	if not GameState.KEY_DEFAULTS.has(action):
		return

	current_action = action

	var value_label := get_node_or_null(
		"Keybinds/" + action + "/RebindButton/Value"
	) as Label

	if value_label != null:
		value_label.text = "PRESS A KEY..."

	set_process_unhandled_key_input(true)


func _unhandled_key_input(event: InputEvent) -> void:
	if current_action == "":
		return

	if not (event is InputEventKey):
		return

	var key_event := event as InputEventKey

	if not key_event.pressed or key_event.echo:
		return

	if key_event.keycode <= 0:
		return

	var code := key_event.keycode

	# Prevent duplicate keybinds.
	for action in keybinds:
		if str(action) != current_action:
			if int(keybinds[action]) == code:
				var value_label := get_node_or_null(
					"Keybinds/" + current_action + "/RebindButton/Value"
				) as Label

				if value_label != null:
					value_label.text = "ALREADY USED"

				return

	# Apply new key.
	keybinds[current_action] = code
	GameState.set_keybind(current_action, code)

	current_action = ""
	set_process_unhandled_key_input(false)

	_refresh()
	get_viewport().set_input_as_handled()


# ==================================================
# RESET KEYBINDS
# ==================================================

func _reset_keys() -> void:
	current_action = ""
	set_process_unhandled_key_input(false)

	keybinds = GameState.KEY_DEFAULTS.duplicate(true)

	for action in keybinds:
		GameState.set_keybind(
			str(action),
			int(keybinds[action])
		)

	GameState.save_game()
	_refresh()


# ==================================================
# SAVE SETTINGS
# ==================================================

func _save() -> void:
	_update_fullscreen_state()

	GameState.data["settings"]["keybinds"] = keybinds.duplicate(true)
	GameState.data["settings"]["music"] = music
	GameState.data["settings"]["sfx"] = sfx
	GameState.data["settings"]["fullscreen"] = fullscreen
	GameState.data["settings"]["auto_pause"] = auto_pause
	GameState.data["settings"]["reduce_motion"] = reduce_motion

	GameState.save_game()

	var return_scene := ""
	if typeof(GameState) != TYPE_NIL and "data" in GameState and GameState.data is Dictionary:
		return_scene = str(GameState.data.get("settings_return_scene", ""))
		GameState.data.erase("settings_return_scene")

	if return_scene != "" and ResourceLoader.exists(return_scene):
		get_tree().change_scene_to_file(return_scene)
		return

	if get_parent() != null and get_parent() != get_tree().root and get_parent() is BattlePauseOverlay:
		queue_free()
		return

	get_tree().change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)
