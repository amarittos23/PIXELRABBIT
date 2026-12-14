extends Node

# Kenney SFX are one-shots. The Arplands is the exploration theme; the
# imported MP3 is the dedicated Battle Arena loop.
const SOUND_PATHS := {
	"ui_click": "res://assets/audio/sfx/ui_click.ogg",
	"ui_hover": "res://assets/audio/sfx/ui_hover.ogg",
	"purchase": "res://assets/audio/sfx/purchase.ogg",
	"book": "res://assets/audio/sfx/book.ogg",
	"door": "res://assets/audio/sfx/door.ogg",
	"footstep": "res://assets/audio/sfx/footstep.ogg",
	"attack": "res://assets/audio/sfx/attack.ogg",
	# Reuse the existing impact cue for skill activation; no new audio asset is required.
	"skill": "res://assets/audio/sfx/attack.ogg",
	"line_clear": "res://assets/audio/sfx/line_clear.ogg",
	"block_lock": "res://assets/audio/sfx/block_lock.ogg",
	"victory": "res://assets/audio/music_cues/victory.ogg",
	"defeat": "res://assets/audio/music_cues/defeat.ogg"
}

const MUSIC_PATHS := {
	"adventure": "res://assets/audio/bgm/the_arplands.ogg",
	"battle": "res://assets/audio/bgm/Battle - Tetris Battle OST Extended [KLK0VH25oME].mp3"
}

const SILENT_DB := -60.0
const DEFAULT_CROSSFADE_TIME := 0.5
const CUE_FADE_TIME := 0.25

var music_volume: float = 0.8
var sfx_volume: float = 0.9
var music_player: AudioStreamPlayer
var music_cue_player: AudioStreamPlayer
var current_music_id: String = ""
var desired_music_id: String = ""
var music_cue_pending: bool = false
var _music_tween: Tween
var _music_request_id: int = 0


func _ready() -> void:
	var settings: Dictionary = GameState.data.get("settings", {})
	music_volume = clampf(float(settings.get("music", 0.8)), 0.0, 1.0)
	sfx_volume = clampf(float(settings.get("sfx", 0.9)), 0.0, 1.0)

	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusicPlayer"
	add_child(music_player)
	play_music("adventure", 0.0)


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	var muted := music_volume <= 0.001
	if is_instance_valid(music_player):
		if _music_cue_is_active():
			# Never allow the background player to resume underneath a music cue.
			music_player.stream_paused = true
		elif muted:
			music_player.stream_paused = true
			music_player.volume_db = SILENT_DB
		else:
			music_player.stream_paused = false
			music_player.volume_db = linear_to_db(music_volume)
	if is_instance_valid(music_cue_player):
		music_cue_player.volume_db = SILENT_DB if muted else linear_to_db(music_volume)


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)


## Selects a single looping background track. The old stream fades out completely
## before the new stream is assigned, so background tracks never overlap.
func play_music(track_id: String, fade_duration: float = DEFAULT_CROSSFADE_TIME) -> void:
	if not MUSIC_PATHS.has(track_id) or not is_instance_valid(music_player):
		return

	desired_music_id = track_id
	if _music_cue_is_active():
		# Results, menus, retries, and other scene changes may happen while a
		# victory/defeat cue is playing. Remember the latest scene's music request.
		return

	if current_music_id == track_id and music_player.stream != null:
		if not music_player.playing:
			music_player.play()
		music_player.stream_paused = music_volume <= 0.001
		return

	_cancel_music_tween()
	_music_request_id += 1
	var request_id := _music_request_id
	var duration := maxf(0.0, fade_duration)

	if music_player.playing and duration > 0.0:
		_music_tween = create_tween()
		_music_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_music_tween.tween_property(music_player, "volume_db", SILENT_DB, duration)
		_music_tween.tween_callback(Callable(self, "_start_music_track").bind(track_id, request_id, duration))
	else:
		_start_music_track(track_id, request_id, duration)


func _start_music_track(track_id: String, request_id: int, fade_duration: float) -> void:
	if request_id != _music_request_id or music_cue_pending or _music_cue_is_active():
		return
	if not MUSIC_PATHS.has(track_id) or desired_music_id != track_id:
		return

	var stream := load(str(MUSIC_PATHS[track_id])) as AudioStream
	if stream == null:
		push_warning("Background music could not be loaded: %s" % track_id)
		return

	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true

	music_player.stop()
	music_player.stream = stream
	current_music_id = track_id
	music_player.volume_db = SILENT_DB
	music_player.play()
	music_player.stream_paused = music_volume <= 0.001

	if music_volume > 0.001 and fade_duration > 0.0:
		_music_tween = create_tween()
		_music_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_music_tween.tween_property(music_player, "volume_db", linear_to_db(music_volume), fade_duration)
	elif music_volume > 0.001:
		music_player.volume_db = linear_to_db(music_volume)


func stop_music() -> void:
	_cancel_music_tween()
	_music_request_id += 1
	music_cue_pending = false
	desired_music_id = ""
	current_music_id = ""
	if is_instance_valid(music_player):
		music_player.stop()
	if is_instance_valid(music_cue_player):
		music_cue_player.stop()
		music_cue_player.queue_free()
		music_cue_player = null


func play_sfx(sound_id: String) -> void:
	if not SOUND_PATHS.has(sound_id) or sfx_volume <= 0.001:
		return
	_play_stream(str(SOUND_PATHS[sound_id]), sfx_volume)


## Victory and defeat are music cues, not background tracks. Fade the current
## BGM out first, play one cue, then resume the latest scene-requested BGM.
func play_music_cue(cue_id: String) -> void:
	if not SOUND_PATHS.has(cue_id) or music_volume <= 0.001:
		return

	var cue_stream := load(str(SOUND_PATHS[cue_id])) as AudioStream
	if cue_stream == null:
		push_warning("Music cue could not be loaded: %s" % cue_id)
		return

	_cancel_music_tween()
	_music_request_id += 1
	var request_id := _music_request_id
	music_cue_pending = true

	if is_instance_valid(music_cue_player):
		music_cue_player.stop()
		music_cue_player.queue_free()
		music_cue_player = null

	if music_player.playing:
		_music_tween = create_tween()
		_music_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_music_tween.tween_property(music_player, "volume_db", SILENT_DB, CUE_FADE_TIME)
		_music_tween.tween_callback(Callable(self, "_start_music_cue").bind(cue_stream, request_id))
	else:
		_start_music_cue(cue_stream, request_id)


func _start_music_cue(stream: AudioStream, request_id: int) -> void:
	if request_id != _music_request_id or not music_cue_pending:
		return

	music_cue_pending = false
	music_player.stop()
	music_cue_player = AudioStreamPlayer.new()
	music_cue_player.name = "MusicCuePlayer"
	music_cue_player.stream = stream
	music_cue_player.volume_db = linear_to_db(maxf(music_volume, 0.001))
	music_cue_player.finished.connect(_on_music_cue_finished)
	add_child(music_cue_player)
	music_cue_player.play()


func _on_music_cue_finished() -> void:
	if is_instance_valid(music_cue_player):
		music_cue_player.queue_free()
	music_cue_player = null
	current_music_id = ""
	if desired_music_id != "":
		play_music(desired_music_id, DEFAULT_CROSSFADE_TIME)


func _music_cue_is_active() -> bool:
	return music_cue_pending or (is_instance_valid(music_cue_player) and music_cue_player.playing)


func _cancel_music_tween() -> void:
	if is_instance_valid(_music_tween) and _music_tween.is_running():
		_music_tween.kill()
	_music_tween = null


func _play_stream(path: String, volume: float) -> void:
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("Audio asset not found: %s" % path)
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = linear_to_db(maxf(volume, 0.001))
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
