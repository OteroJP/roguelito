extends Node2D

const _COMBAT_ROOM_SCENE_PATH := "res://main.tscn"

@onready var _play_button: Button = $VBoxContainer/Button
@onready var _exit_button: Button = $VBoxContainer/Button3


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)
	_exit_button.pressed.connect(_on_exit_pressed)


func _on_play_pressed() -> void:
	# Prepare the game. For now the game is the combat room as-is.
	get_tree().change_scene_to_file(_COMBAT_ROOM_SCENE_PATH)


func _on_exit_pressed() -> void:
	get_tree().quit()
