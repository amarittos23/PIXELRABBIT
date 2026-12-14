extends Control

const ENDING_DIALOGUE: Array[Dictionary] = [
	{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "VILLIAN has been defeated, and the Heartlight is free. It was never a weapon — its power grows when the valley shares its light."},
	{"speaker": "RABBITZ", "portrait": "rabbitz", "text": "Are the woods, the cave, the village and the shrine safe now? Will the guardians be themselves again?"},
	{"speaker": "MANTIQUEST", "portrait": "mantiquest", "text": "Yes. The corruption has lifted. The Moss Slime, Cave Wraith, Ruin Goblin and Ice Golem are free, and the Heartlight has returned to its resting place."},
	{"speaker": "PIGCHANT", "portrait": "pigchant", "text": "Then let's go home! Everyone in Greenhaven deserves to see the valley shine again!"},
	{"speaker": "NARRATION", "portrait": "group", "text": "Across all five lands, the lights return. The Whispering Woods bloom, the Hollow Cave glows, the Forgotten Village relights its lanterns, and Frostfall Shrine awakens. VILLIAN's darkness is gone, and Greenhaven celebrates the heroes who brought the Heartlight home."}
]

@export var ground_scroll_speed: float = -140.0
@export var mantiquest_scale: Vector2 = Vector2(0.519, 0.5)

var dialogue_index := 0
var ending_finished := false


func _ready() -> void:
	AudioManager.play_music("adventure")
	var credits_btn := get_node_or_null("CreditsButton") as BaseButton
	var village_btn := get_node_or_null("VillageButton") as BaseButton
	var next_btn := get_node_or_null("NextDialogueButton") as BaseButton

	if credits_btn != null:
		credits_btn.pressed.connect(_battle_results)
		credits_btn.visible = false
	if village_btn != null:
		village_btn.pressed.connect(_credits)
		village_btn.visible = false
	if next_btn != null:
		next_btn.pressed.connect(_next_dialogue)

	_apply_actor_scales()
	_show_dialogue()


func _apply_actor_scales() -> void:
	var manti := get_node_or_null("Mantiquest") as AnimatedSprite2D
	if manti != null:
		manti.scale = mantiquest_scale


func _process(delta: float) -> void:
	var ground := get_node_or_null("Ground")
	if ground == null:
		return

	if ground is Parallax2D:
		ground.autoscroll.x = ground_scroll_speed
	elif ground is ParallaxBackground:
		ground.scroll_base_offset.x += ground_scroll_speed * delta
	elif ground is CanvasItem and ground.material is ShaderMaterial:
		var mat := ground.material as ShaderMaterial
		if "speed" in mat:
			mat.set_shader_parameter("speed", ground_scroll_speed * 0.002)
	elif ground is Node2D:
		ground.position.x += ground_scroll_speed * delta


func _show_dialogue() -> void:
	var entry: Dictionary = ENDING_DIALOGUE[dialogue_index]
	var title_label := get_node_or_null("Title")
	if title_label != null and "text" in title_label:
		title_label.text = "THE HEARTLIGHT RETURNS"

	var speaker := str(entry.get("speaker", "NARRATION"))
	var speaker_label := get_node_or_null("SpeakerLabel")
	if speaker_label != null and "text" in speaker_label:
		speaker_label.text = speaker
		var speaker_colors := {
			"MANTIQUEST": Color(0.18, 1.0, 0.32, 1.0),
			"RABBITZ": Color(1.0, 0.84, 0.40, 1.0),
			"PIGCHANT": Color(1.0, 0.70, 0.42, 1.0),
			"NARRATION": Color(0.96, 0.90, 0.72, 1.0)
		}
		if speaker_label.has_method("add_theme_color_override"):
			speaker_label.add_theme_color_override("font_color", speaker_colors.get(speaker, Color.WHITE))

	var story_text := get_node_or_null("StoryText")
	if story_text != null and "text" in story_text:
		story_text.text = "[center]%s[/center]" % str(entry.get("text", ""))

	var actors := {
		"rabbitz": get_node_or_null("Rabbitz") as AnimatedSprite2D,
		"pigchant": get_node_or_null("Pigchant") as AnimatedSprite2D,
		"mantiquest": get_node_or_null("Mantiquest") as AnimatedSprite2D
	}
	var portrait := str(entry.get("portrait", "group"))
	for key in actors:
		var actor: AnimatedSprite2D = actors[key]
		if actor == null:
			continue
		actor.visible = (portrait == "group") or portrait == key
		if actor.visible:
			_play_actor(actor, key)

	var button_label := get_node_or_null("NextDialogueButton/ButtonLabel")
	if button_label != null and "text" in button_label:
		if dialogue_index == ENDING_DIALOGUE.size() - 1:
			button_label.text = "FINISH"
		else:
			button_label.text = "NEXT"


func _play_actor(actor: AnimatedSprite2D, key: String = "") -> void:
	if actor.sprite_frames == null:
		return

	if key == "mantiquest":
		for anim_name in ["Fly", "fly", "idle"]:
			if actor.sprite_frames.has_animation(anim_name):
				actor.play(anim_name)
				return

	if actor.sprite_frames.has_animation("talk"):
		actor.play("talk")
	elif actor.sprite_frames.has_animation("idle"):
		actor.play("idle")


func _next_dialogue() -> void:
	if ending_finished:
		return
	if dialogue_index < ENDING_DIALOGUE.size() - 1:
		dialogue_index += 1
		_show_dialogue()
		return

	ending_finished = true

	var title_label := get_node_or_null("Title")
	if title_label != null and "text" in title_label:
		title_label.text = "THE LIGHT RETURNS"

	var speaker_label := get_node_or_null("SpeakerLabel")
	if speaker_label != null and "text" in speaker_label:
		speaker_label.text = "EPILOGUE"

	var story_text := get_node_or_null("StoryText")
	if story_text != null and "text" in story_text:
		story_text.text = "[center]The Heartlight has been restored. Peace returns to Greenhaven, and a new day begins for the five lands.\n\n[b]Thank you for playing PIXELRABBIT![/b][/center]"

	var next_btn := get_node_or_null("NextDialogueButton") as CanvasItem
	var credits_btn := get_node_or_null("CreditsButton") as CanvasItem
	var village_btn := get_node_or_null("VillageButton") as CanvasItem

	if next_btn != null:
		next_btn.visible = false
	if credits_btn != null:
		credits_btn.visible = true
		var result_label := credits_btn.get_node_or_null("L") as Label
		if result_label != null:
			result_label.text = "BATTLE RESULTS"
	if village_btn != null:
		village_btn.visible = true
		var credits_label := village_btn.get_node_or_null("L") as Label
		if credits_label != null:
			credits_label.text = "CREDITS"

	for node_name in ["Rabbitz", "Pigchant", "Mantiquest"]:
		var actor := get_node_or_null(node_name) as AnimatedSprite2D
		if actor != null:
			actor.visible = true
			if node_name == "Mantiquest":
				actor.scale = mantiquest_scale
				_play_actor(actor, "mantiquest")
			elif actor.sprite_frames != null and actor.sprite_frames.has_animation("idle"):
				actor.play("idle")


func _battle_results() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/battle_results.tscn")


func _credits() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/credits.tscn")
