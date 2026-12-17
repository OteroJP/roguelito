class_name DisplayController
extends RefCounted

signal focus_changed(has_focus: bool)
signal window_minimized
signal window_restored

const _MODE_MAP: Dictionary[DisplaySettings.ScreenMode, DisplayServer.WindowMode] = {
	DisplaySettings.ScreenMode.WINDOWED: DisplayServer.WINDOW_MODE_WINDOWED,
	DisplaySettings.ScreenMode.BORDERLESS: DisplayServer.WINDOW_MODE_FULLSCREEN,
	DisplaySettings.ScreenMode.FULLSCREEN: DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN,
}

var _window: Window
var _settings: DisplaySettings

func _init(owner: Node, settings: DisplaySettings) -> void:
	_window = owner.get_window()
	_settings = settings
	_connect_window_signals()

func _connect_window_signals() -> void:
	_window.focus_entered.connect(_on_focus_entered)
	_window.focus_exited.connect(_on_focus_exited)
	_window.size_changed.connect(_on_size_changed)

# --- Display Mode & Settings ---

func apply_preferences() -> void:
	set_screen_mode(_settings.screen_mode)
	set_vsync(_settings.vsync)

func set_screen_mode(mode: DisplaySettings.ScreenMode) -> void:
	if not OS.has_feature("pc"):
		return
	if not _MODE_MAP.has(mode):
		push_warning("DisplayController: Unknown screen mode %s." % mode)
		return

	var target_mode := _MODE_MAP[mode]
	if DisplayServer.window_get_mode() != target_mode:
		DisplayServer.window_set_mode(target_mode)

func get_screen_mode() -> DisplaySettings.ScreenMode:
	var current := DisplayServer.window_get_mode()
	for mode: DisplaySettings.ScreenMode in _MODE_MAP:
		if _MODE_MAP[mode] == current:
			return mode
	return DisplaySettings.ScreenMode.WINDOWED

func set_vsync(enabled: bool) -> void:
	var vsync_mode := DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode() != vsync_mode:
		DisplayServer.window_set_vsync_mode(vsync_mode)

func is_vsync_enabled() -> bool:
	return DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED

# --- State Queries ---

func has_focus() -> bool:
	return _window.has_focus()

func is_minimized() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED

# --- Internal Signal Translation ---

func _on_focus_entered() -> void:
	focus_changed.emit(true)

func _on_focus_exited() -> void:
	focus_changed.emit(false)

func _on_size_changed() -> void:
	if is_minimized():
		window_minimized.emit()
	else:
		window_restored.emit()
