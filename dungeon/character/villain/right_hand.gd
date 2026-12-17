extends Node2D


var FOCUS_POSITION: Vector2 = Vector2(0,-90)
var TARGET_DEGREES: float = 12

var original_position: Vector2
var tween: Tween


func _ready() -> void:
	original_position = position


func focus_orb() -> void:
	if tween:		
		tween.kill() # Abort the previous animation.	
	tween = create_tween()
	tween.tween_property(self, "position", position+FOCUS_POSITION, 1)
	tween.tween_property(self, "rotation_degrees", TARGET_DEGREES, 0.75)
	tween.set_parallel()
