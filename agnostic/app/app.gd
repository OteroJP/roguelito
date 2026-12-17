# app.gd (Autoload: App)
extends Node

const _SETTINGS_PATH := "user://settings.tres"

var _settings: AppSettings
var _display: DisplayController
var _audio: AudioController
var _is_registered: bool = false


# Called explicitly by Boot.tscn during the startup sequence
func register() -> void:
	if _is_registered:
		return

	_settings = _load_settings()
	_display = DisplayController.new(self, _settings.display)
	_audio = AudioController.new(self, _settings.audio)

	_connect_policies()
	_display.apply_preferences()
	_audio.apply_preferences(_display.is_minimized())
	_audio.set_playback_state(_display.is_minimized() or not _display.has_focus())

	_is_registered = true

# --- Application Policies (The ONLY place controllers coordinate) ---

func _connect_policies() -> void:
	_display.focus_changed.connect(_on_window_focus_changed)
	_display.window_minimized.connect(_on_window_minimized)
	_display.window_restored.connect(_on_window_restored)

func _on_window_focus_changed(has_focus: bool) -> void:
	if _display.is_minimized():
		return
	_audio.set_playback_state(not has_focus)

func _on_window_minimized() -> void:
	_audio.set_playback_state(true)
	_audio.apply_bus(AudioSettings.Bus.SFX, true)

func _on_window_restored() -> void:
	_audio.apply_bus(AudioSettings.Bus.SFX, false)
	_audio.set_playback_state(not _display.has_focus())

func _is_bus_policy_muted(bus: AudioSettings.Bus) -> bool:
	return bus == AudioSettings.Bus.SFX and _display.is_minimized()

# --- Settings Persistence & Default Hardware Setup ---

func _load_settings() -> AppSettings:
	if not ResourceLoader.exists(_SETTINGS_PATH):
		return AppSettings.new()

	var loaded := ResourceLoader.load(
		_SETTINGS_PATH, "", ResourceLoader.CACHE_MODE_IGNORE
	) as AppSettings
	if loaded == null:
		push_warning("App: Could not load settings. Using defaults.")
		return AppSettings.new()

	loaded.ensure_sections()
	return loaded

func save_settings() -> void:
	if _settings == null:
		push_warning("App: Cannot save settings before register().")
		return

	var err := ResourceSaver.save(_settings, _SETTINGS_PATH)
	if err != OK:
		push_error("App: Could not save settings (%s)." % error_string(err))

# --- High-Level Facade for Game & UI (Encapsulating Controllers) ---

func play_music(stream: AudioStream, fade_duration: float = 0.5) -> void:
	_audio.play_music(stream, fade_duration, fade_duration)

# Transient runtime transition: does not change the user's preferred volume.
func transition_sfx_volume(target_linear: float, duration: float) -> Tween:
	return _audio.fade_bus(AudioSettings.Bus.SFX, target_linear, duration)

func set_bus_volume(bus: AudioSettings.Bus, linear_value: float) -> void:
	var bus_settings := _settings.audio.get_bus(bus)
	bus_settings.volume = clampf(linear_value, 0.0, 1.0)
	_audio.apply_bus(bus, _is_bus_policy_muted(bus))

func get_bus_volume(bus: AudioSettings.Bus) -> float:
	return _settings.audio.get_bus(bus).volume

func set_bus_muted(bus: AudioSettings.Bus, muted: bool) -> void:
	var bus_settings := _settings.audio.get_bus(bus)
	bus_settings.muted = muted
	_audio.apply_bus(bus, _is_bus_policy_muted(bus))

func is_bus_muted(bus: AudioSettings.Bus) -> bool:
	return _settings.audio.get_bus(bus).muted

func set_screen_mode(mode: DisplaySettings.ScreenMode) -> void:
	_settings.display.screen_mode = mode
	_display.set_screen_mode(mode)

func get_screen_mode() -> DisplaySettings.ScreenMode:
	return _settings.display.screen_mode

func set_vsync(enabled: bool) -> void:
	_settings.display.vsync = enabled
	_display.set_vsync(enabled)

func is_vsync_enabled() -> bool:
	return _settings.display.vsync
