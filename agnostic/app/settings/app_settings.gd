class_name AppSettings extends Resource

@export var version: int = 1
@export var display: DisplaySettings
@export var audio: AudioSettings


func _init() -> void:
	ensure_sections()


func ensure_sections() -> void:
	if display == null:
		display = DisplaySettings.new()
	if audio == null:
		audio = AudioSettings.new()
