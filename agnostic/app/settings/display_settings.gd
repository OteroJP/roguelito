class_name DisplaySettings extends Resource

enum ScreenMode {
	WINDOWED,
	BORDERLESS,
	FULLSCREEN,
}

@export var screen_mode: ScreenMode = ScreenMode.BORDERLESS
@export var vsync: bool = true
