class_name AudioSettings extends Resource

enum Bus {
	MASTER,
	MUSIC,
	SFX,
	UI, # sonidos para Control Nodes
	#AMBIENT
}

@export var master: BusSettings
@export var music: BusSettings
@export var sfx: BusSettings
@export var ui: BusSettings


func _init() -> void:
	_ensure_sections()


func get_bus(bus: Bus) -> BusSettings:
	_ensure_sections()
	match bus:
		Bus.MASTER:
			return master
		Bus.MUSIC:
			return music
		Bus.SFX:
			return sfx
		Bus.UI:
			return ui
	return null


func get_bus_name(bus: Bus) -> StringName:
	match bus:
		Bus.MASTER:
			return &"Master"
		Bus.MUSIC:
			return &"Music"
		Bus.SFX:
			return &"SFX"
		Bus.UI:
			return &"UI"
	return &""


func _ensure_sections() -> void:
	if master == null:
		master = _make_bus_settings(Bus.MASTER)
	if music == null:
		music = _make_bus_settings(Bus.MUSIC)
	if sfx == null:
		sfx = _make_bus_settings(Bus.SFX)
	if ui == null:
		ui = _make_bus_settings(Bus.UI)


func _make_bus_settings(bus: Bus) -> BusSettings:
	var bus_settings := BusSettings.new()
	bus_settings.resource_name = str(get_bus_name(bus))
	return bus_settings
