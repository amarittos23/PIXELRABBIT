extends CanvasLayer

## Reusable full-screen fade transition for scene changes.
## The overlay stays in this autoload across the outgoing and incoming scenes.

const DEFAULT_FADE_DURATION := 0.45

var _overlay: ColorRect
var _transitioning := false


func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS

	_overlay = ColorRect.new()
	_overlay.name = "FadeOverlay"
	_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)


## Fades to black, changes the scene only after the fade completes, then fades
## the new scene in. Calls made during an active transition are ignored.
func change_scene(target_scene: String, fade_duration: float = DEFAULT_FADE_DURATION) -> void:
	if _transitioning:
		return
	if not ResourceLoader.exists(target_scene):
		push_error("SceneTransition: Scene does not exist: %s" % target_scene)
		return

	_transitioning = true
	var duration := maxf(0.05, fade_duration)
	_overlay.color.a = 0.0
	_overlay.visible = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var fade_out := create_tween()
	fade_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_out.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(_overlay, "color:a", 1.0, duration)
	await fade_out.finished

	var error := get_tree().change_scene_to_file(target_scene)
	if error != OK:
		push_error("SceneTransition: Could not open '%s'. Error: %d" % [target_scene, error])
		await _fade_overlay_to(0.0, duration)
		_finish_transition()
		return

	await get_tree().process_frame
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _fade_overlay_to(0.0, duration)
	_finish_transition()


func _fade_overlay_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_overlay, "color:a", alpha, duration)
	await tween.finished


func _finish_transition() -> void:
	_overlay.color.a = 0.0
	_overlay.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false

func is_transitioning() -> bool:
	return _transitioning

