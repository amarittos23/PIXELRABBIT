extends RefCounted
class_name PixelUI

const BG := "res://assets/ui/360_F_699597569_29Kfh8oYvNFweONelrxgboM92IlUeLgW.jpg"
const WOOD_BUTTON := preload("res://assets/ui/wood_button_tile.png")

static func background(parent: Control, path: String = BG) -> TextureRect:
    # Prefer the TextureRect authored in the .tscn so the background is visible
    # and editable in Godot's 2D editor before the game is run.
    var texture := parent.get_node_or_null("BackgroundArtwork") as TextureRect
    if texture == null:
        texture = TextureRect.new()
        texture.name = "BackgroundArtwork"
        texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        texture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        parent.add_child(texture)
        parent.move_child(texture, 0)
    if texture.texture == null:
        texture.texture = load(path) as Texture2D
    return texture

static func chapter_background(parent: Control, chapter: int) -> Control:
    var default_bg := parent.get_node_or_null("BackgroundArtwork")
    if default_bg != null:
        default_bg.visible = false
    var old_bg := parent.get_node_or_null("ChapterBackground")
    if old_bg != null:
        old_bg.queue_free()
    var scene_paths := {
        1:"res://scenes/backgrounds/chapter1_whispering_woods.tscn",
        2:"res://scenes/backgrounds/chapter2_hollow_cave.tscn",
        3:"res://scenes/backgrounds/chapter3_forgotten_village.tscn",
        4:"res://scenes/backgrounds/chapter4_frostfall_shrine.tscn",
        5:"res://scenes/backgrounds/chapter5_dark_keep.tscn"
    }
    var path := str(scene_paths.get(clampi(chapter, 1, 5), BG))
    var packed := load(path) as PackedScene
    if packed == null:
        if default_bg is TextureRect:
            default_bg.visible = true
        return background(parent)
    var instance := packed.instantiate() as Control
    instance.name = "ChapterBackground"
    instance.mouse_filter = Control.MOUSE_FILTER_IGNORE
    instance.z_index = -100
    parent.add_child(instance)
    parent.move_child(instance, 0)
    return instance

static func image_panel(parent: Control, pos: Vector2, size: Vector2, tint: Color = Color(1.0, 0.93, 0.78, 0.96)) -> NinePatchRect:
    # Use the imported wood PNG as a 9-slice image panel. The corner pixels
    # remain intact; the center sections tile instead of stretching artwork.
    var panel := NinePatchRect.new()
    panel.texture = WOOD_BUTTON
    panel.position = pos
    panel.size = size
    panel.patch_margin_left = 12
    panel.patch_margin_top = 12
    panel.patch_margin_right = 12
    panel.patch_margin_bottom = 12
    panel.axis_stretch_horizontal = 1
    panel.axis_stretch_vertical = 1
    panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    panel.modulate = tint
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(panel)
    return panel

static func label(parent: Control, text: String, pos: Vector2, size: Vector2, font_size: int = 22, color: Color = Color(1.0, 0.92, 0.76, 1.0), center: bool = false) -> Label:
    var node := Label.new()
    node.text = text
    node.position = pos
    node.size = size
    node.add_theme_font_size_override("font_size", font_size)
    node.add_theme_color_override("font_color", color)
    node.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.035, 1.0))
    node.add_theme_constant_override("outline_size", 3)
    node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    if center:
        node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    parent.add_child(node)
    return node

static func button(parent: Control, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
    # A real imported image panel sits behind a transparent Button control.
    # The Button contributes only interactive text and input handling.
    var panel := image_panel(parent, pos, size, Color(1.0, 0.94, 0.80, 1.0))
    var node := Button.new()
    node.text = text
    node.position = pos
    node.size = size
    node.flat = true
    node.add_theme_font_size_override("font_size", 18)
    node.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
    node.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.86, 1.0))
    node.add_theme_color_override("font_pressed_color", Color(0.9, 0.80, 0.62, 1.0))
    node.add_theme_color_override("font_outline_color", Color(0.12, 0.06, 0.03, 1.0))
    node.add_theme_constant_override("outline_size", 4)
    node.pressed.connect(callback)
    node.pressed.connect(func(): AudioManager.play_sfx("ui_click"))
    node.mouse_entered.connect(func(): AudioManager.play_sfx("ui_hover"))
    node.mouse_entered.connect(func(): panel.modulate = Color(1.18, 1.10, 0.88, 1.0))
    node.mouse_exited.connect(func(): panel.modulate = Color(1.0, 0.94, 0.80, 1.0))
    node.button_down.connect(func(): panel.modulate = Color(0.82, 0.72, 0.56, 1.0))
    node.button_up.connect(func(): panel.modulate = Color(1.12, 1.02, 0.82, 1.0))
    parent.add_child(node)
    return node

static func character(parent: Control, scene_path: String, pos: Vector2, scale_value: Vector2 = Vector2.ONE, animation: String = "idle") -> AnimatedSprite2D:
    # Reuse a character instance authored in the scene tree when possible.
    # This lets designers move/scale it and edit SpriteFrames directly in Godot.
    var character_name := scene_path.get_file().get_basename().capitalize()
    var sprite := parent.get_node_or_null(character_name) as AnimatedSprite2D
    if sprite == null:
        var scene := load(scene_path) as PackedScene
        if scene == null:
            push_error("Missing character scene: %s" % scene_path)
            return null
        sprite = scene.instantiate() as AnimatedSprite2D
        sprite.name = character_name
        parent.add_child(sprite)
        # Only dynamically-instanced characters receive script defaults.
        # Existing scene-authored instances retain their editable position/scale.
        sprite.position = pos
        sprite.scale = scale_value
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    if sprite.sprite_frames and sprite.sprite_frames.has_animation(animation):
        sprite.play(animation)
    return sprite

static func textured_button(parent: Control, texture_path: String, pos: Vector2, size: Vector2, callback: Callable) -> TextureButton:
    var btn := TextureButton.new()
    var tex := load(texture_path) as Texture2D
    btn.texture_normal = tex
    btn.texture_hover = tex
    btn.texture_pressed = tex
    btn.position = pos
    btn.size = size
    btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    btn.pressed.connect(callback)
    btn.pressed.connect(func(): AudioManager.play_sfx("ui_click"))
    btn.mouse_entered.connect(func(): AudioManager.play_sfx("ui_hover"))
    btn.mouse_entered.connect(func(): btn.modulate = Color(1.15, 1.08, 0.86, 1.0))
    btn.mouse_exited.connect(func(): btn.modulate = Color.WHITE)
    btn.button_down.connect(func(): btn.modulate = Color(0.82, 0.76, 0.64, 1.0))
    btn.button_up.connect(func(): btn.modulate = Color(1.08, 1.02, 0.90, 1.0))
    parent.add_child(btn)
    return btn
