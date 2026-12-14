extends Control

const OPPONENT_NODES: Array[String] = [
	"TextureRect/ChapterOpponent1",
	"TextureRect/ChapterOpponent2",
	"TextureRect/ChapterOpponent3",
	"TextureRect/ChapterOpponent4",
	"TextureRect/ChapterBoss"
]

# Every chapter has a short, connected conversation that sets up its battle.
# Portraits are actual AnimatedSprite2D instances in story_dialogue.tscn.
const CHAPTER_DIALOGUES := {
	1: [
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The Whispering Woods have fallen silent. The Heartlight is fading, and a strange black moss is spreading through the forest. This corruption is not natural."},
		{"speaker": "RABBITZ", "portrait": "rabbitz", "text": "The Moss Slime is guarding the path. I'll stop the spread and protect the forest!"},
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The moss carries a faint blue spark. Follow it toward Hollow Cave. Someone is moving the Heartlight's fragments, and the woods are only the beginning."}
	],
	2: [
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The blue sparks from the forest lead beneath the hills. The Hollow Cave once sheltered one of the Heartlight's crystal fragments."},
		{"speaker": "PIGCHANT", "portrait": "pigchant", "text": "The Cave Wraith is guarding it. Look at the mark on the stone — it matches the black moss from the woods!"},
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The fragment bears the seal of a keep far to the north. Someone has been corrupting the guardians and gathering the Heartlight's pieces."},
		{"speaker": "RABBITZ", "portrait": "rabbitz", "text": "Then the next clue is in the Forgotten Village. We'll follow the fragment's light."}
	],
	3: [
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The crystal fragment points to the Forgotten Village. Its lanterns once carried the Heartlight's glow across the valley."},
		{"speaker": "PIGCHANT", "portrait": "pigchant", "text": "The Ruin Goblin stole the lantern key. It says a cloaked master promised it power in exchange for keeping the watchtower dark."},
		{"speaker": "RABBITZ", "portrait": "rabbitz", "text": "The same enemy is behind all of this. We'll take back the key and light the tower!"},
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The watchtower's beam will reveal the oldest seal at Frostfall Shrine. The clues are leading us closer to the one in the Dark Keep."}
	],
	4: [
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "The watchtower's beam has opened the way to Frostfall Shrine. The Ice Golem was once a guardian of the Heartlight, but the same dark mark has twisted it."},
		{"speaker": "PIGCHANT", "portrait": "pigchant", "text": "The seal is cracking. I can see the Dark Keep beyond the ice — that cloaked master must be VILLIAN!"},
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "VILLIAN has stolen the Heartlight and corrupted its four guardians to keep anyone from reaching him. The shrine is the final seal."},
		{"speaker": "RABBITZ", "portrait": "rabbitz", "text": "Then we end this at the Dark Keep. The Heartlight belongs to the whole valley!"}
	],
	5: [
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "Beyond these gates is the source of the corruption. VILLIAN stole the Heartlight, twisted its four guardians and used the fragments to spread darkness across every land."},
		{"speaker": "VILLIAN", "portrait": "enemy", "text": "I weakened the guardians and turned their lands against one another. With the Heartlight under my control, the whole valley will bow to me!"},
		{"speaker": "RABBITZ", "portrait": "rabbitz", "text": "You took the light that kept everyone connected. The valley belongs to its people — we're taking the Heartlight back!"},
		{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "This is the final battle. Defeat VILLIAN, restore the Heartlight and free all four guardians from his corruption."}
	]
}

var chapter := 1
var dialogue_entries: Array = []
var dialogue_index := 0
var dialogue_complete := false
var _transition_started := false


func _ready() -> void:
	chapter = clampi(int(GameState.data.get("current_chapter", 1)), 1, 5)
	dialogue_entries = CHAPTER_DIALOGUES.get(chapter, [])

	var back_button := get_node_or_null("BackButton") as BaseButton
	var begin_button := get_node_or_null("BeginButton") as BaseButton
	var next_button := get_node_or_null("NextDialogueButton") as BaseButton

	if back_button != null:
		back_button.pressed.connect(_back)
	else:
		push_error("Story Dialogue: BackButton is missing.")

	if begin_button != null:
		begin_button.pressed.connect(_begin)
		begin_button.visible = false
	else:
		push_error("Story Dialogue: BeginButton is missing.")

	if next_button != null:
		next_button.pressed.connect(_next_dialogue)
	else:
		push_error("Story Dialogue: NextDialogueButton is missing.")

	AudioManager.play_music("adventure")
	AudioManager.play_sfx("book")

	var title_label := get_node_or_null("ChapterTitle") as Label
	var story_label := get_node_or_null("StoryText") as RichTextLabel
	var opponent_label := get_node_or_null("OpponentText") as Label
	if title_label == null or story_label == null or opponent_label == null:
		push_error("Story Dialogue: A required text node is missing.")
		return

	title_label.text = "CHAPTER %d — %s" % [chapter, ChapterData.name_for(chapter)]
	opponent_label.text = "OPPONENT: %s • TARGET: %s" % [ChapterData.enemy_for(chapter), str(ChapterData.target_for(chapter))]

	var default_background := get_node_or_null("BackgroundArtwork") as TextureRect
	if default_background != null:
		default_background.visible = false

	var chapter_preview := get_node_or_null("ChapterBackgroundPreview") as Control
	if chapter_preview != null:
		chapter_preview.visible = chapter == 1

	if chapter > 1:
		var packed_background := load(ChapterData.background_scene_for(chapter)) as PackedScene
		if packed_background != null:
			var background_instance := packed_background.instantiate()
			background_instance.name = "ActiveChapterBackground"
			add_child(background_instance)
			move_child(background_instance, 0)
		else:
			push_error("Story Dialogue: Background failed to load.")

	for node_name in OPPONENT_NODES:
		var opponent := get_node_or_null(node_name)
		if opponent != null:
			opponent.visible = false

	var opponent_node := get_node_or_null(OPPONENT_NODES[chapter - 1])
	if opponent_node == null:
		push_error("Story Dialogue: Selected opponent is missing.")
		return
	opponent_node.visible = true
	_play_node_animation(opponent_node, "idle")

	_show_dialogue()
	print("STORY DIALOGUE READY: Chapter ", chapter)


func _show_dialogue() -> void:
	if dialogue_entries.is_empty():
		push_error("Story Dialogue: No dialogue entries for chapter %d." % chapter)
		return

	var entry: Dictionary = dialogue_entries[dialogue_index]
	var speaker := str(entry.get("speaker", "MANTIQUEST"))
	var portrait := str(entry.get("portrait", "mantiquest"))
	var story_label := $StoryText as RichTextLabel
	var speaker_label := $QuestTellerName as Label
	story_label.text = "[center]%s[/center]" % str(entry.get("text", ""))
	speaker_label.text = speaker
	var speaker_colors := {
		"MANTIQUEST": Color(0.18, 1.0, 0.32, 1.0),
		"RABBITZ": Color(1.0, 0.84, 0.40, 1.0),
		"PIGCHANT": Color(1.0, 0.70, 0.42, 1.0),
		"VILLIAN": Color(1.0, 0.28, 0.25, 1.0)
	}
	speaker_label.add_theme_color_override("font_color", speaker_colors.get(speaker, Color.WHITE))

	var mantiquest := get_node_or_null("Mantiquest") as AnimatedSprite2D
	var rabbitz := get_node_or_null("DialogueRabbitz") as AnimatedSprite2D
	var pigchant := get_node_or_null("DialoguePigchant") as AnimatedSprite2D
	if mantiquest != null:
		mantiquest.visible = portrait == "mantiquest"
	if rabbitz != null:
		rabbitz.visible = portrait == "rabbitz"
	if pigchant != null:
		pigchant.visible = portrait == "pigchant"

	if mantiquest != null and mantiquest.visible:
		_play_sprite_dialogue(mantiquest)
	if rabbitz != null and rabbitz.visible:
		_play_sprite_dialogue(rabbitz)
	if pigchant != null and pigchant.visible:
		_play_sprite_dialogue(pigchant)
	if portrait == "enemy":
		var enemy_node := get_node_or_null(OPPONENT_NODES[chapter - 1])
		if enemy_node != null:
			_play_node_animation(enemy_node, "idle")

	var next_button := $NextDialogueButton as BaseButton
	var next_label := $NextDialogueButton/ButtonLabel as Label
	var last_entry := dialogue_index >= dialogue_entries.size() - 1
	next_button.visible = not last_entry
	if next_label != null:
		next_label.text = "NEXT"
	var begin_button := $BeginButton as BaseButton
	begin_button.visible = last_entry
	dialogue_complete = last_entry


func _play_sprite_dialogue(sprite: AnimatedSprite2D) -> void:
	if sprite.sprite_frames == null:
		return
	if sprite.sprite_frames.has_animation("talk"):
		sprite.play("talk")
	elif sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")


func _play_node_animation(node: Node, preferred: String) -> void:
	if node is AnimatedSprite2D:
		var sprite := node as AnimatedSprite2D
		if sprite.sprite_frames == null:
			return
		if sprite.sprite_frames.has_animation(preferred):
			sprite.play(preferred)
		elif sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")
	elif node.has_node("AnimationPlayer"):
		var animation_player := node.get_node("AnimationPlayer") as AnimationPlayer
		if animation_player != null and animation_player.has_animation(preferred):
			animation_player.play(preferred)


func _next_dialogue() -> void:
	if dialogue_index >= dialogue_entries.size() - 1:
		return
	dialogue_index += 1
	_show_dialogue()


func _begin() -> void:
	if _transition_started or not dialogue_complete:
		return
	var selected_chapter := int(GameState.data.get("current_chapter", 1))
	if not GameState.is_unlocked(selected_chapter):
		push_warning("Cannot enter a locked chapter.")
		return

	_transition_started = true
	var begin_button := get_node_or_null("BeginButton") as BaseButton
	var next_button := get_node_or_null("NextDialogueButton") as BaseButton
	var back_button := get_node_or_null("BackButton") as BaseButton
	if begin_button != null:
		begin_button.disabled = true
	if next_button != null:
		next_button.disabled = true
	if back_button != null:
		back_button.disabled = true

	SceneTransition.change_scene("res://scenes/gameplay/battle_arena.tscn")


func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/adventure_map.tscn")
