class_name AudioController extends RefCounted

const _MIN_LINEAR := 0.0001
const _SILENT_DB := -80.0
const _ACTIVE_DB := 0.0

var _owner: Node
var _settings: AudioSettings
var _bus_tweens: Dictionary[AudioSettings.Bus, Tween] = {}
var _music_player: AudioStreamPlayer
var _fade_tween: Tween
var _playback_paused: bool = false


func _init(owner: Node, settings: AudioSettings) -> void:
	_owner = owner
	_settings = settings
	_setup_player()


func _setup_player() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = _settings.get_bus_name(AudioSettings.Bus.MUSIC)
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_owner.add_child(_music_player)


func _bus_index(bus: AudioSettings.Bus) -> int:
	var bus_name := _settings.get_bus_name(bus)
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		push_error("AudioController: AudioServer bus '%s' does not exist." % bus_name)
	return index


# --- Control de Volúmenes (para el menú de Opciones) ---
# Settings are read-only inputs here. The effective policy mute is passed in
# by App, so this controller never owns preference or policy state.
func apply_preferences(sfx_policy_muted: bool = false) -> void:
	for bus: AudioSettings.Bus in AudioSettings.Bus.values():
		apply_bus(bus, sfx_policy_muted and bus == AudioSettings.Bus.SFX)


func apply_bus(bus: AudioSettings.Bus, policy_muted: bool = false) -> void:
	_kill_bus_tween(bus)

	var index := _bus_index(bus)
	if index < 0:
		return

	var bus_settings := _settings.get_bus(bus)
	_apply_bus_output(index, bus_settings.volume, bus_settings.muted or policy_muted)


func _apply_bus_output(index: int, linear_volume: float, muted: bool) -> void:
	var volume := clampf(linear_volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(
		index, linear_to_db(clampf(volume, _MIN_LINEAR, 1.0))
	)
	AudioServer.set_bus_mute(index, muted or volume <= _MIN_LINEAR)


func _kill_bus_tween(bus: AudioSettings.Bus) -> void:
	if _bus_tweens.has(bus) and _bus_tweens[bus].is_valid():
		_bus_tweens[bus].kill()


# Transient output transition: it never writes to settings and never changes
# mute state, so a preference/policy mute cannot be overridden by a fade.
func fade_bus(
	bus: AudioSettings.Bus, target_linear: float, duration: float
) -> Tween:
	_kill_bus_tween(bus)

	var index := _bus_index(bus)
	if index < 0:
		return null

	var target := clampf(target_linear, 0.0, 1.0)
	if duration <= 0.0:
		_apply_output_volume(index, target)
		return null

	var start_linear := _get_effective_volume(index)
	var tween := _owner.create_tween()
	tween.tween_method(
		func(val: float) -> void: _apply_output_volume(index, val),
		start_linear,
		target,
		duration
	)
	_bus_tweens[bus] = tween
	return tween


func _apply_output_volume(index: int, linear_volume: float) -> void:
	AudioServer.set_bus_volume_db(
		index, linear_to_db(clampf(linear_volume, _MIN_LINEAR, 1.0))
	)


func _get_effective_volume(index: int) -> float:
	if AudioServer.is_bus_mute(index):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(index))


# --- Control de Reproducción ---
func play_music(stream: AudioStream, fade_out: float, fade_in: float) -> void:
	var should_fade_out: bool = (
		fade_out > 0.0 and _music_player.playing and not _music_player.stream_paused
	)
	var should_fade_in: bool = stream != null and fade_in > 0.0
	var start_db: float = _SILENT_DB if stream == null or fade_in > 0.0 else _ACTIVE_DB

	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

	if not should_fade_out and not should_fade_in:
		_fade_tween = null
		_replace_music_stream(stream, start_db)
		return

	_fade_tween = _owner.create_tween()
	if should_fade_out:
		_fade_tween.tween_property(_music_player, "volume_db", _SILENT_DB, fade_out)
	_fade_tween.tween_callback(_replace_music_stream.bind(stream, start_db))
	if should_fade_in:
		_fade_tween.tween_property(_music_player, "volume_db", _ACTIVE_DB, fade_in)
	if _playback_paused:
		_fade_tween.pause()


func set_playback_state(paused: bool) -> void:
	_playback_paused = paused
	if _music_player.playing:
		_music_player.stream_paused = paused
		if _fade_tween and _fade_tween.is_valid():
			(_fade_tween.pause if paused else _fade_tween.play).call()


func _replace_music_stream(stream: AudioStream, initial_volume_db: float) -> void:
	_music_player.stop()
	_music_player.stream_paused = false
	_music_player.stream = stream
	_music_player.volume_db = initial_volume_db

	if stream != null:
		_music_player.play()
		_music_player.stream_paused = _playback_paused
