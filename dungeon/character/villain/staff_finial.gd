extends Sprite2D


@onready var First: PathFollow2D = %First
@onready var Second: PathFollow2D = %Second
@onready var Third: PathFollow2D = %Third
@onready var Fourth: PathFollow2D = %Fourth
# Called when the node enters the scene tree for the first time.

var spots: Array[PathFollow2D] = []

func _ready() -> void:
	spots = [%First,
		%Secon,
		%Third,
		%Fourth,
		]


func get_spot(position: int) -> PathFollow2D:
	return spots[position % spots.size()] if spots.size()>0 else null


func add_status_icon(spot: PathFollow2D, status_textture: AtlasTexture) -> Sprite2D:
	var icon: Sprite2D = Sprite2D.new()
	icon.texture = status_textture
	#add tween here
	spot.add_child(icon)
	# connect signal to _remove_status_icon?
	return icon
	
	
func remove_status_icon(spot: PathFollow2D, status_textture: AtlasTexture) -> void:
	var icon: Sprite2D = spot.get_child(0) as Sprite2D
	#add tween here
	icon.queue_free()
	


		
		
		
		
