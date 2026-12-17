extends Node

const _MENU_SCENE_PATH := "res://scenes/menu.tscn"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# 0. Load settings and options.
	# 1. Adjust window and audio mixer.
	App.register()

	# 2. Show godot icon.
	# 3. Start loader.
	# 4. Search for saved games.
	# 5. Prepare Ui and Game singletons.

	get_tree().call_deferred("change_scene_to_file", _MENU_SCENE_PATH)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# update_loader
	pass
