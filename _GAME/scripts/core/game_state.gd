
extends Node

const SAVE_PATH := "user://pixelrabbit_save.json"

const DEFAULT_DATA := {
	"nickname": "",
	"currency": 150,
	"starting_currency_initialized": true,
	"currency_migration_v2": true,
	"currency_migration_v3": true,
	"currency_migration_v4": true,
	"current_chapter": 1,
	"unlocked_chapters": [1],
	"completed_chapters": [],
	"inventory": {},
	"loadout": ["", "", ""],
	"settings": {
		"music": 0.8,
		"sfx": 0.9,
		"fullscreen": false,
		"auto_pause": true,
		"reduce_motion": false,
		"keybinds": {}
	}
}

const KEY_DEFAULTS := {
	"move_left": 65,
	"move_right": 68,
	"rotate": 87,
	"soft_drop": 83,
	"hard_drop": 32,
	"hold": 67,
	"skill_1": 49,
	"skill_2": 50,
	"skill_3": 51,
	"pause": KEY_ESCAPE
}

var data: Dictionary = {}


func _ready() -> void:
	load_game()
	_apply_startup_settings()


func _apply_startup_settings() -> void:
	var s: Dictionary = data.get("settings", {})
	if bool(s.get("fullscreen", false)):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func get_keybinds() -> Dictionary:
	var s: Dictionary = data.get("settings", {})
	var binds: Dictionary = s.get("keybinds", {}).duplicate()
	for action in KEY_DEFAULTS:
		if not binds.has(action):
			binds[action] = KEY_DEFAULTS[action]
	return binds


func set_keybind(action: String, code: int) -> void:
	if not KEY_DEFAULTS.has(action) or code <= 0:
		return
	var s: Dictionary = data.get("settings", {})
	var binds: Dictionary = s.get("keybinds", {}).duplicate()
	binds[action] = code
	s["keybinds"] = binds
	data["settings"] = s
	save_game()


# ==========================================
# LOAD GAME
# ==========================================

func load_game() -> void:
	data = DEFAULT_DATA.duplicate(true)

	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("Unable to open save file.")
		return

	var save_text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(save_text)

	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Invalid save data. Default data will be used.")
		return

	# Restore existing saved information.
	_merge_defaults(parsed)

	# One-time currency migration.
	# Older saves receive at least 150 coins.
	if not bool(parsed.get("currency_migration_v4", false)):

		data["currency"] = maxi(
			int(data.get("currency", 0)),
			150
		)

		data["starting_currency_initialized"] = true
		data["currency_migration_v2"] = true
		data["currency_migration_v3"] = true
		data["currency_migration_v4"] = true

		print("PIXELRABBIT: Currency migration completed.")
		print("PIXELRABBIT: Updated coins: ", data["currency"])

		save_game()


# ==========================================
# MERGE SAVE DATA WITH DEFAULT VALUES
# ==========================================

func _merge_defaults(loaded: Dictionary) -> void:

	# Nickname.
	if typeof(loaded.get("nickname", "")) == TYPE_STRING:
		data["nickname"] = str(
			loaded.get("nickname", "")
		).strip_edges().substr(0, 16)

	# Currency.
	var saved_currency: Variant = loaded.get("currency", 150)

	if typeof(saved_currency) in [TYPE_INT, TYPE_FLOAT]:
		data["currency"] = maxi(
			0,
			int(saved_currency)
		)

	# Current chapter.
	var saved_chapter: Variant = loaded.get("current_chapter", 1)

	if typeof(saved_chapter) in [TYPE_INT, TYPE_FLOAT]:
		data["current_chapter"] = clampi(
			int(saved_chapter),
			1,
			5
		)

	# Unlocked and completed chapters.
	for key in ["unlocked_chapters", "completed_chapters"]:

		var source: Variant = loaded.get(
			key,
			DEFAULT_DATA[key]
		)

		if typeof(source) == TYPE_ARRAY:
			var clean: Array[int] = []

			for value in source:
				if typeof(value) in [TYPE_INT, TYPE_FLOAT]:
					var chapter: int = clampi(
						int(value),
						1,
						5
					)

					if not clean.has(chapter):
						clean.append(chapter)

			if key == "unlocked_chapters" and not clean.has(1):
				clean.push_front(1)

			data[key] = clean

	# Inventory.
	var source_inventory: Variant = loaded.get("inventory", {})

	if typeof(source_inventory) == TYPE_DICTIONARY:
		var clean_inventory: Dictionary = {}

		for item_id in source_inventory:
			var quantity: Variant = source_inventory[item_id]

			if typeof(quantity) in [TYPE_INT, TYPE_FLOAT]:
				clean_inventory[str(item_id)] = maxi(
					0,
					int(quantity)
				)

		data["inventory"] = clean_inventory

	# Equipment loadout.
	var source_loadout: Variant = loaded.get(
		"loadout",
		["", "", ""]
	)

	if typeof(source_loadout) == TYPE_ARRAY:
		var clean_loadout: Array[String] = [
			"",
			"",
			""
		]

		for index in range(mini(3, source_loadout.size())):
			if typeof(source_loadout[index]) == TYPE_STRING:
				clean_loadout[index] = str(
					source_loadout[index]
				)

		data["loadout"] = clean_loadout

	# Restore every settings field, not only volume. Older saves are merged
	# with defaults so custom keybinds survive restarting the game.
	var source_settings: Variant = loaded.get("settings", {})
	var clean_settings: Dictionary = DEFAULT_DATA["settings"].duplicate(true)
	if typeof(source_settings) == TYPE_DICTIONARY:
		for key in ["music", "sfx"]:
			var volume: Variant = source_settings.get(key, clean_settings[key])
			if typeof(volume) in [TYPE_INT, TYPE_FLOAT]:
				clean_settings[key] = clampf(float(volume), 0.0, 1.0)
		for key in ["fullscreen", "auto_pause", "reduce_motion"]:
			if source_settings.has(key):
				clean_settings[key] = bool(source_settings[key])
		var source_binds: Variant = source_settings.get("keybinds", {})
		if typeof(source_binds) == TYPE_DICTIONARY:
			var clean_binds: Dictionary = {}
			for action in KEY_DEFAULTS:
				var code: Variant = source_binds.get(action, KEY_DEFAULTS[action])
				if typeof(code) in [TYPE_INT, TYPE_FLOAT] and int(code) > 0:
					clean_binds[action] = int(code)
				else:
					clean_binds[action] = KEY_DEFAULTS[action]
			clean_settings["keybinds"] = clean_binds
	data["settings"] = clean_settings


# ==========================================
# SAVE GAME
# ==========================================

func save_game() -> void:

	var file := FileAccess.open(
		SAVE_PATH,
		FileAccess.WRITE
	)

	if file == null:
		push_error(
			"Unable to write PixelRabbit save file: %s"
			% FileAccess.get_open_error()
		)
		return

	file.store_string(JSON.stringify(data, "\t"))
	file.close()


# ==========================================
# START NEW GAME
# ==========================================

func start_new_game() -> void:

	var saved_settings: Dictionary = data.get(
		"settings",
		DEFAULT_DATA["settings"]
	).duplicate(true)

	data = DEFAULT_DATA.duplicate(true)

	data["settings"] = saved_settings

	save_game()


# ==========================================
# SET NICKNAME
# ==========================================

func set_nickname(value: String) -> bool:

	var clean: String = value.strip_edges()

	if clean.length() < 2 or clean.length() > 16:
		return false

	data["nickname"] = clean

	save_game()

	return true


# ==========================================
# CHAPTER UNLOCK SYNCHRONIZATION
# ==========================================

func sync_chapter_progress() -> void:

	_rebuild_chapter_unlocks()
	save_game()


func _rebuild_chapter_unlocks() -> void:

	var unlocked: Array = data.get(
		"unlocked_chapters",
		[1]
	)

	var completed: Array = data.get(
		"completed_chapters",
		[]
	)

	# Chapter 1 is always unlocked.
	var clean_unlocked: Array[int] = [1]

	# Preserve existing valid unlocks.
	for value in unlocked:
		if typeof(value) in [TYPE_INT, TYPE_FLOAT]:
			var chapter_number: int = int(value)

			if chapter_number >= 1 and chapter_number <= 5:
				if not clean_unlocked.has(chapter_number):
					clean_unlocked.append(chapter_number)

	# Completing a chapter unlocks the next chapter.
	for value in completed:
		if typeof(value) in [TYPE_INT, TYPE_FLOAT]:
			var completed_number: int = int(value)

			if completed_number >= 1 and completed_number < 5:
				var next_chapter: int = completed_number + 1

				if not clean_unlocked.has(next_chapter):
					clean_unlocked.append(next_chapter)

	clean_unlocked.sort()

	data["unlocked_chapters"] = clean_unlocked


# ==========================================
# UNLOCK CHAPTER
# ==========================================

func unlock_chapter(chapter: int) -> void:

	if chapter < 1 or chapter > 5:
		return

	var unlocked: Array = data.get(
		"unlocked_chapters",
		[1]
	)

	if not unlocked.has(chapter):
		unlocked.append(chapter)

	data["unlocked_chapters"] = unlocked

	_rebuild_chapter_unlocks()
	save_game()


# ==========================================
# COMPLETE CHAPTER
# ==========================================

func complete_chapter(chapter: int) -> void:

	if chapter < 1 or chapter > 5:
		return

	var completed: Array = data.get(
		"completed_chapters",
		[]
	)

	# Record completed chapter.
	if not completed.has(chapter):
		completed.append(chapter)

	data["completed_chapters"] = completed

	# Automatically unlock the next chapter.
	_rebuild_chapter_unlocks()

	save_game()

	print("CHAPTER COMPLETED: ", chapter)
	print("UNLOCKED CHAPTERS: ", data["unlocked_chapters"])


# ==========================================
# CHECK CHAPTER UNLOCK
# ==========================================

func is_unlocked(chapter: int) -> bool:

	if chapter < 1 or chapter > 5:
		return false

	var unlocked: Array = data.get(
		"unlocked_chapters",
		[1]
	)

	return unlocked.has(chapter)


# ==========================================
# PURCHASE ITEM
# ==========================================

func purchase_item(
	item_id: String,
	cost: int,
	quantity: int = 1
) -> bool:

	# Validate purchase information.
	if item_id.strip_edges().is_empty():
		return false

	if cost <= 0 or quantity <= 0:
		return false

	# Get current coins.
	var current_coins: int = int(
		data.get("currency", 0)
	)

	# Check sufficient coins.
	if current_coins < cost:
		return false

	# Get inventory.
	var inventory: Dictionary = data.get(
		"inventory",
		{}
	)

	# Deduct coins.
	data["currency"] = current_coins - cost

	# Add purchased item charges.
	inventory[item_id] = (
		int(inventory.get(item_id, 0)) + quantity
	)

	data["inventory"] = inventory

	# Save updated currency and inventory.
	save_game()

	return true


# ==========================================
# EQUIP ITEM
# ==========================================

func equip_item(item_id: String) -> bool:

	var inventory: Dictionary = data.get(
		"inventory",
		{}
	)

	# Check if item is owned.
	if int(inventory.get(item_id, 0)) <= 0:
		return false

	var loadout: Array = data.get(
		"loadout",
		["", "", ""]
	)

	# Prevent duplicate equipment.
	if loadout.has(item_id):
		return false

	# Find an empty slot.
	var slot: int = loadout.find("")

	if slot < 0:
		return false

	# Equip item.
	loadout[slot] = item_id

	data["loadout"] = loadout

	save_game()

	return true


# ==========================================
# UNEQUIP ITEM
# ==========================================

func unequip_slot(index: int) -> void:

	var loadout: Array = data.get(
		"loadout",
		["", "", ""]
	)

	if index >= 0 and index < loadout.size():
		loadout[index] = ""

		data["loadout"] = loadout

		save_game()
