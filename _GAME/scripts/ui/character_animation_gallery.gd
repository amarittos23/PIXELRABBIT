extends Control

# Preview scene for editing supplied SpriteFrames resources.
# Number keys select a character; LEFT / RIGHT changes that character's animation.
const CHARACTER_NAMES: Array[String] = ["Rabbitz", "Pigchant", "Mantiquest", "Villian"]
const ANIMATION_SETS: Dictionary = {
	"Rabbitz": ["idle", "walk", "run", "attack", "jump"],
	"Pigchant": ["idle", "walk"],
	"Mantiquest": ["idle", "talk"],
	"Villian": ["idle", "walk", "run", "attack", "hurt", "death", "jump"]
}

var selected_character: int = 0
var animation_indices: Array[int] = [0, 0, 0, 0]


func _ready() -> void:
	for character_name: String in CHARACTER_NAMES:
		var sprite := get_node_or_null(character_name) as AnimatedSprite2D
		if sprite == null or sprite.sprite_frames == null:
			continue
		var animations: Array = ANIMATION_SETS[character_name]
		var initial: String = str(animations[0])
		if sprite.sprite_frames.has_animation(initial):
			sprite.play(initial)
	UI_hint()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	if key_event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
		selected_character = int(key_event.keycode) - int(KEY_1)
		return

	if key_event.keycode != KEY_LEFT and key_event.keycode != KEY_RIGHT:
		return

	var character_name: String = CHARACTER_NAMES[selected_character]
	var sprite := get_node_or_null(character_name) as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		return

	var available: Array = ANIMATION_SETS[character_name]
	if available.is_empty():
		return
	var step: int = -1 if key_event.keycode == KEY_LEFT else 1
	animation_indices[selected_character] = posmod(
		animation_indices[selected_character] + step,
		available.size()
	)
	var target: String = str(available[animation_indices[selected_character]])
	if sprite.sprite_frames.has_animation(target):
		sprite.play(target)

	var status := get_node_or_null("AnimationStatus") as Label
	if status != null:
		status.text = "%s  •  %s" % [character_name.to_upper(), target.to_upper()]


func UI_hint() -> void:
	var status := Label.new()
	status.name = "AnimationStatus"
	status.position = Vector2(390, 625)
	status.size = Vector2(500, 34)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.text = "1–4 SELECT CHARACTER  •  LEFT / RIGHT CHANGE ANIMATION"
	add_child(status)
