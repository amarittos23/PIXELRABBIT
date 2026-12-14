
extends Control

const ItemCatalog = preload("res://scripts/core/item_catalog.gd")
const ITEMS := ItemCatalog.ITEMS

var money_label: Label
var inventory_label: Label
var loadout_label: Label
var notice: Label

var item_cards: Array[Control] = []


func _ready() -> void:
	# Find the main shop labels safely.
	money_label = find_child("MoneyLabel", true, false) as Label
	inventory_label = find_child("InventoryLabel", true, false) as Label
	loadout_label = find_child("LoadoutLabel", true, false) as Label
	notice = find_child("Notice", true, false) as Label

	# Play shop entrance sound.
	AudioManager.play_sfx("door")

	# Start Pigchant's idle animation.
	var pigchant := get_node_or_null("Pigchant") as AnimatedSprite2D

	if pigchant != null and pigchant.sprite_frames != null:
		if pigchant.sprite_frames.has_animation("idle"):
			pigchant.play("idle")

	# Prepare six item cards.
	item_cards.resize(ITEMS.size())

	for index in range(mini(ITEMS.size(), 6)):
		var card_name: String = "Card%d" % (index + 1)
		var card := get_node_or_null(card_name) as Control

		if card == null:
			push_error("SHOP ERROR: " + card_name + " is missing.")
			continue

		item_cards[index] = card
		var item: Dictionary = ITEMS[index]

		# Find card labels.
		var title_label := card.get_node_or_null("Title") as Label
		var description_label := card.get_node_or_null("Description") as Label
		var owned_label := card.get_node_or_null("Owned") as Label

		if title_label == null:
			push_error(card_name + "/Title is missing.")
			continue

		if description_label == null:
			push_error(card_name + "/Description is missing.")
			continue

		if owned_label == null:
			push_error(card_name + "/Owned is missing.")
			continue

		# Set item information.
		title_label.text = str(item["name"]).to_upper()
		description_label.text = str(item["description"])

		# Load item icon.
		var icon_node: Node = card.get_node_or_null("Icon")

		if icon_node is TextureRect:
			var texture := load(str(item["icon"])) as Texture2D

			if texture != null:
				(icon_node as TextureRect).texture = texture

		elif icon_node is AnimatedSprite2D:
			if item_id_for_animation(str(item["id"])):
				var animated_icon := icon_node as AnimatedSprite2D

				if animated_icon.sprite_frames != null:
					if animated_icon.sprite_frames.has_animation("spin_South"):
						animated_icon.play("spin_South")

		# Connect Buy button.
		var buy_button := card.get_node_or_null("BuyButton") as BaseButton

		if buy_button != null:
			buy_button.pressed.connect(_buy.bind(str(item["id"])))
		else:
			push_error(card_name + "/BuyButton is missing.")

		# Connect Equip button.
		var equip_button := card.get_node_or_null("EquipButton") as BaseButton

		if equip_button != null:
			if not equip_button.pressed.is_connected(_equip.bind(str(item["id"]))):
				equip_button.pressed.connect(
					_equip.bind(str(item["id"]))
				)
		else:
			push_error(card_name + "/EquipButton is missing.")

	# Connect equipment clear button.
	var clear_button := get_node_or_null("LoadoutPanel/ClearLastButton") as BaseButton

	if clear_button != null:
		if not clear_button.pressed.is_connected(_clear_last):
			clear_button.pressed.connect(_clear_last)
	else:
		push_error("LoadoutPanel/ClearLastButton is missing.")

	# Connect Back button.
	# Supports Button and TextureButton, including nested nodes.
	var back_button := find_child("BackButton", true, false) as BaseButton

	if back_button != null:
		if not back_button.pressed.is_connected(_back):
			back_button.pressed.connect(_back)

		print("SHOP: Back button connected at ", back_button.get_path())
	else:
		push_error("SHOP ERROR: BackButton was not found.")

	_refresh()


func _show_notice(message: String) -> void:
	if notice != null:
		notice.text = message
	else:
		push_warning("Shop Notice label is missing: " + message)


func _buy(item_id: String) -> void:
	var item: Dictionary = ItemCatalog.get_by_id(item_id)

	if item.is_empty():
		_show_notice("Item not found.")
		return

	var price: int = int(item.get("price", -1))
	var quantity: int = int(item.get("charges_per_purchase", 1))

	if price <= 0:
		_show_notice("Invalid item price.")
		push_error("SHOP: Invalid price for " + item_id)
		return

	var current_coins: int = int(GameState.data.get("currency", 0))

	print("Purchase: ", item_id)
	print("Price: ", price)
	print("Available coins: ", current_coins)

	if not GameState.purchase_item(item_id, price, quantity):
		_show_notice("Not enough coins!")
	else:
		AudioManager.play_sfx("purchase")
		_show_notice("%s purchased!" % str(item["name"]))

	_refresh()


func _equip(item_id: String) -> void:
	if GameState.equip_item(item_id):
		_show_notice("Item equipped.")
	else:
		_show_notice("Buy it first, or clear an equipment slot.")

	_refresh()


func _clear_last() -> void:
	var loadout: Array = GameState.data.get("loadout", ["", "", ""])

	for index in range(loadout.size() - 1, -1, -1):
		if str(loadout[index]) != "":
			GameState.unequip_slot(index)
			_show_notice("Equipment slot %d cleared." % (index + 1))
			_refresh()
			return

	_show_notice("All three equipment slots are empty.")


func _inventory_summary() -> String:
	var total: int = 0
	var inventory: Dictionary = GameState.data.get("inventory", {})

	for value in inventory.values():
		total += int(value)

	return "INVENTORY: %d \nITEM" % total


func _loadout_text() -> String:
	var lines: PackedStringArray = ["EQUIPPED ITEMS"]
	var loadout: Array = GameState.data.get("loadout", ["", "", ""])

	for index in range(3):
		var item_name: String = "EMPTY"

		if index < loadout.size():
			if str(loadout[index]) != "":
				item_name = str(loadout[index]).replace("_", " ").to_upper()

		lines.append("SLOT %d — %s" % [index + 1, item_name])

	return "\n".join(lines)


func _refresh() -> void:
	# Update money.
	if money_label != null:
		money_label.text = "COINS: %d" % int(GameState.data.get("currency", 0))

	# Update inventory.
	if inventory_label != null:
		inventory_label.text = _inventory_summary()

	# Update equipment.
	if loadout_label != null:
		loadout_label.text = _loadout_text()

	var inventory: Dictionary = GameState.data.get("inventory", {})

	# Update each item card.
	for index in range(mini(ITEMS.size(), item_cards.size())):
		var card: Control = item_cards[index]

		if card == null:
			continue

		var item: Dictionary = ITEMS[index]
		var owned_label := card.get_node_or_null("Owned") as Label

		if owned_label != null:
			owned_label.text = "OWNED %d • %d COINS" % [
				int(inventory.get(item["id"], 0)),
				int(item["price"])
			]


func _back() -> void:
	print("Returning to Village Hub...")

	var scene_path: String = "res://scenes/ui/village_hub.tscn"
	var error: int = get_tree().change_scene_to_file(scene_path)

	if error != OK:
		push_error("Failed to return to Village Hub. Error: " + str(error))


func item_id_for_animation(item_id: String) -> bool:
	return item_id == "lucky_clover"
